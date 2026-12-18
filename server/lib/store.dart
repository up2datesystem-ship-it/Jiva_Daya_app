import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:postgres/postgres.dart';

import 'ledger.dart';
import 'seed.dart';

class PostgresStore {
  PostgresStore(this._connection);

  final Connection _connection;
  static PostgresStore? _instance;

  static Future<PostgresStore> open() async {
    final existing = _instance;
    // Reopen if Postgres dropped the connection, instead of failing forever.
    if (existing != null && existing._connection.isOpen) return existing;
    _instance = null;
    final url = Platform.environment['DATABASE_URL'];
    if (url == null || url.isEmpty) {
      throw ApiException(500, 'DATABASE_URL is not set.');
    }
    final uri = Uri.parse(url);
    final userInfo = uri.userInfo.split(':');
    final connection = await Connection.open(
      Endpoint(
        host: uri.host,
        port: uri.hasPort ? uri.port : 5432,
        database: uri.path.replaceFirst('/', ''),
        username: Uri.decodeComponent(userInfo.first),
        password: userInfo.length > 1
            ? Uri.decodeComponent(userInfo.sublist(1).join(':'))
            : null,
      ),
      settings: ConnectionSettings(sslMode: SslMode.require),
    );
    final store = PostgresStore(connection);
    await store._ensure();
    _instance = store;
    return store;
  }

  /// Runs [action] on the ledger in one transaction. Pass `write: false` for
  /// reads so they do not rewrite the tables.
  Future<T> run<T>(T Function(Ledger ledger) action, {bool write = true}) {
    return _connection.runTx((session) async {
      await session.execute(
        'lock table catalog_items, stock_orders, stock_order_items, devotees, '
        'issuance_records, issuance_line_items, settlement_payments, counters '
        'in share row exclusive mode',
      );
      final ledger = await _load(session);
      final result = action(ledger);
      if (write) await _save(session, ledger);
      return result;
    });
  }

  static const sessionHours = 12;
  static const _pbkdf2Iterations = 10000;

  static List<int> _pbkdf2HmacSha256(
    List<int> password,
    List<int> salt,
    int iterations,
    int keyLength,
  ) {
    final hmac = Hmac(sha256, password);
    final numBlocks = (keyLength + 31) ~/ 32;
    final output = <int>[];
    for (var block = 1; block <= numBlocks; block++) {
      final blockBytes = [
        (block >> 24) & 0xff,
        (block >> 16) & 0xff,
        (block >> 8) & 0xff,
        block & 0xff,
      ];
      var u = hmac.convert([...salt, ...blockBytes]).bytes;
      final t = List<int>.from(u);
      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      output.addAll(t);
    }
    return output.sublist(0, keyLength);
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  static String hashPin(String pin, [String? salt]) {
    final s = salt ??
        base64Url.encode(
          List<int>.generate(16, (_) => Random.secure().nextInt(256)),
        );
    final derived = _pbkdf2HmacSha256(
      utf8.encode(pin),
      utf8.encode(s),
      _pbkdf2Iterations,
      32,
    );
    return 'pbkdf2\$$_pbkdf2Iterations\$$s\$${base64Url.encode(derived)}';
  }

  static bool verifyPin(String pin, String stored) {
    if (stored.startsWith('pbkdf2\$')) {
      final parts = stored.split('\$');
      if (parts.length != 4) return false;
      final iterations = int.tryParse(parts[1]);
      if (iterations == null || iterations <= 0) return false;
      final derived = _pbkdf2HmacSha256(
        utf8.encode(pin),
        utf8.encode(parts[2]),
        iterations,
        32,
      );
      return _constantTimeEquals(base64Url.encode(derived), parts[3]);
    }
    // Legacy salted SHA-256 format: <salt>:<hex>
    final parts = stored.split(':');
    if (parts.length != 2) return false;
    final digest = sha256.convert(utf8.encode('${parts[0]}:$pin')).toString();
    return _constantTimeEquals('${parts[0]}:$digest', stored);
  }

  Future<void> deleteSession(String token) async {
    await _connection.execute(
      Sql.named('delete from sessions where token = @token'),
      parameters: {'token': token},
    );
  }

  Future<String> createSession(String role, String name, String email) async {
    final random = Random.secure();
    final token = base64Url.encode(List<int>.generate(32, (_) => random.nextInt(256)));
    await _connection.execute(
      Sql.named(
        'insert into sessions (token, role, name, email) '
        'values (@token, @role, @name, @email)',
      ),
      parameters: {'token': token, 'role': role, 'name': name, 'email': email},
    );
    return token;
  }

  /// Returns (role, name, email) for a live token, or null.
  Future<(String, String, String)?> findSession(String token) async {
    final rows = await _connection.execute(
      Sql.named(
        "select role, name, coalesce(email, '') as email from sessions where token = @token "
        "and created_at > now() - interval '$sessionHours hours'",
      ),
      parameters: {'token': token},
    );
    if (rows.isEmpty) return null;
    final map = rows.first.toColumnMap();
    return (
      map['role'] as String,
      map['name'] as String,
      map['email'] as String,
    );
  }

  Future<Map<String, Object?>> authenticateEmail({
    required String email,
    required String pin,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || !normalized.contains('@')) {
      throw ApiException(400, 'Enter a valid email address.');
    }
    if (pin.trim().isEmpty) {
      throw ApiException(400, 'PIN is required.');
    }
    final rows = await _connection.execute(
      Sql.named(
        'select id, email, name, role, pin_hash, is_active '
        'from users where lower(email) = @email limit 1',
      ),
      parameters: {'email': normalized},
    );
    if (rows.isEmpty) {
      throw ApiException(401, 'No account found for this email address.');
    }
    final map = rows.first.toColumnMap();
    if (map['is_active'] != true) {
      throw ApiException(403, 'Access for this email is disabled. Contact Admin.');
    }
    final storedHash = map['pin_hash'] as String;
    if (!verifyPin(pin, storedHash)) {
      throw ApiException(401, 'Incorrect PIN for this email.');
    }
    if (!storedHash.startsWith('pbkdf2\$')) {
      await _connection.execute(
        Sql.named('update users set pin_hash = @pinHash where id = @id'),
        parameters: {'id': map['id'] as String, 'pinHash': hashPin(pin)},
      );
    }
    return {
      'id': map['id'] as String,
      'email': map['email'] as String,
      'name': map['name'] as String,
      'role': map['role'] as String,
    };
  }

  Future<List<Map<String, Object?>>> listUsers() async {
    final rows = await _connection.execute(
      'select id, email, name, role, is_active, created_at '
      'from users order by created_at asc',
    );
    return [
      for (final row in rows)
        () {
          final map = row.toColumnMap();
          return {
            'id': map['id'] as String,
            'email': map['email'] as String,
            'name': map['name'] as String,
            'role': map['role'] as String,
            'isActive': map['is_active'] as bool,
            'createdAt': (map['created_at'] as DateTime).toUtc().toIso8601String(),
          };
        }(),
    ];
  }

  Future<Map<String, Object?>> createUser({
    required String email,
    required String name,
    required String role,
    required String pin,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = name.trim();
    final trimmedPin = pin.trim();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      throw ApiException(400, 'Enter a valid email address.');
    }
    if (trimmedName.isEmpty) {
      throw ApiException(400, 'Name is required.');
    }
    if (role != 'admin' && role != 'coordinator') {
      throw ApiException(400, 'Role must be admin or coordinator.');
    }
    if (trimmedPin.length < 4) {
      throw ApiException(400, 'PIN must be at least 4 characters.');
    }
    final existing = await _connection.execute(
      Sql.named('select id from users where lower(email) = @email limit 1'),
      parameters: {'email': normalizedEmail},
    );
    if (existing.isNotEmpty) {
      throw ApiException(409, 'This email address already has login access.');
    }
    final id = 'u-${DateTime.now().microsecondsSinceEpoch}';
    final pinHash = hashPin(trimmedPin);
    await _connection.execute(
      Sql.named(
        'insert into users (id, email, name, role, pin_hash, is_active) '
        'values (@id, @email, @name, @role, @pinHash, true)',
      ),
      parameters: {
        'id': id,
        'email': normalizedEmail,
        'name': trimmedName,
        'role': role,
        'pinHash': pinHash,
      },
    );
    return {
      'id': id,
      'email': normalizedEmail,
      'name': trimmedName,
      'role': role,
      'isActive': true,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
  }

  Future<Map<String, Object?>> updateUser({
    required String id,
    String? name,
    String? role,
    bool? isActive,
    String? pin,
  }) async {
    final rows = await _connection.execute(
      Sql.named('select id, email, name, role, is_active, created_at from users where id = @id'),
      parameters: {'id': id},
    );
    if (rows.isEmpty) {
      throw ApiException(404, 'User not found.');
    }
    final current = rows.first.toColumnMap();
    final nextRole = role ?? current['role'] as String;
    final nextActive = isActive ?? current['is_active'] as bool;
    if (nextRole != 'admin' && nextRole != 'coordinator') {
      throw ApiException(400, 'Role must be admin or coordinator.');
    }
    if ((current['role'] == 'admin' && current['is_active'] == true) &&
        (nextRole != 'admin' || !nextActive)) {
      final otherAdmins = await _connection.execute(
        Sql.named(
          "select count(*) as n from users where role = 'admin' and is_active = true and id <> @id",
        ),
        parameters: {'id': id},
      );
      final n = otherAdmins.first.toColumnMap()['n'];
      if (n == 0 || n == '0') {
        throw ApiException(400, 'Cannot remove or disable the last active admin.');
      }
    }
    final nextName = (name ?? current['name'] as String).trim();
    if (nextName.isEmpty) {
      throw ApiException(400, 'Name cannot be empty.');
    }
    if (pin != null && pin.trim().isNotEmpty && pin.trim().length < 4) {
      throw ApiException(400, 'PIN must be at least 4 characters.');
    }
    if (pin != null && pin.trim().isNotEmpty) {
      await _connection.execute(
        Sql.named(
          'update users set name = @name, role = @role, is_active = @active, pin_hash = @pinHash where id = @id',
        ),
        parameters: {
          'id': id,
          'name': nextName,
          'role': nextRole,
          'active': nextActive,
          'pinHash': hashPin(pin.trim()),
        },
      );
    } else {
      await _connection.execute(
        Sql.named(
          'update users set name = @name, role = @role, is_active = @active where id = @id',
        ),
        parameters: {
          'id': id,
          'name': nextName,
          'role': nextRole,
          'active': nextActive,
        },
      );
    }
    return {
      'id': id,
      'email': current['email'] as String,
      'name': nextName,
      'role': nextRole,
      'isActive': nextActive,
      'createdAt': (current['created_at'] as DateTime).toUtc().toIso8601String(),
    };
  }

  Future<void> _ensure() async {
    for (final statement in _schema) {
      await _connection.execute(statement);
    }
    final count = await _connection.execute('select count(*) as n from catalog_items');
    final n = count.first.toColumnMap()['n'];
    if (n == 0 || n == '0') {
      await _connection.runTx((session) async {
        await _save(session, seedLedger());
      });
    }
    final userCount = await _connection.execute('select count(*) as n from users');
    final u = userCount.first.toColumnMap()['n'];
    if (u == 0 || u == '0') {
      final adminEmail = (Platform.environment['ADMIN_EMAIL'] ?? 'admin@iskconhubballi.com')
          .trim()
          .toLowerCase();
      final adminPin = (Platform.environment['ADMIN_PIN'] ?? '1111').trim();
      final coordEmail =
          (Platform.environment['COORDINATOR_EMAIL'] ?? 'coordinator@iskconhubballi.com')
              .trim()
              .toLowerCase();
      final coordPin = (Platform.environment['COORDINATOR_PIN'] ?? '2222').trim();
      await _connection.execute(
        Sql.named(
          'insert into users (id, email, name, role, pin_hash, is_active) '
          'values (@id, @email, @name, @role, @pinHash, true)',
        ),
        parameters: {
          'id': 'u-admin-1',
          'email': adminEmail,
          'name': 'Stock Incharge',
          'role': 'admin',
          'pinHash': hashPin(adminPin),
        },
      );
      await _connection.execute(
        Sql.named(
          'insert into users (id, email, name, role, pin_hash, is_active) '
          'values (@id, @email, @name, @role, @pinHash, true)',
        ),
        parameters: {
          'id': 'u-coord-1',
          'email': coordEmail,
          'name': 'Counter Seva',
          'role': 'coordinator',
          'pinHash': hashPin(coordPin),
        },
      );
    }
  }
}

Future<Ledger> _load(Session session) async {
  final counters = await session.execute('select * from counters where id = 1');
  final counter = counters.isEmpty ? null : counters.first.toColumnMap();
  final items = await session.execute('select * from catalog_items order by id');
  final devotees = await session.execute('select * from devotees order by full_name');
  final orders = await session.execute('select * from stock_orders order by order_date');
  final orderItems = await session.execute('select * from stock_order_items order by id');
  final issuances = await session.execute('select * from issuance_records order by issued_at');
  final lines = await session.execute('select * from issuance_line_items order by id');
  final payments = await session.execute('select * from settlement_payments order by paid_at');

  final linesByOrder = <String, List<OrderLine>>{};
  for (final row in orderItems) {
    final map = row.toColumnMap();
    final orderId = map['order_id'] as String;
    linesByOrder.putIfAbsent(orderId, () => []).add(
          OrderLine(
            itemId: map['item_id'] as String,
            itemTitle: map['item_title'] as String,
            quantity: map['quantity'] as int,
            unitCostPrice: (map['unit_cost_price'] as num).toDouble(),
          ),
        );
  }
  final linesByIssuance = <String, List<IssuanceLine>>{};
  for (final row in lines) {
    final map = row.toColumnMap();
    final issuanceId = map['issuance_id'] as String;
    linesByIssuance.putIfAbsent(issuanceId, () => []).add(
          IssuanceLine(
            itemId: map['item_id'] as String,
            title: map['title'] as String,
            language: map['language'] as String?,
            category: map['category'] as String,
            qtyIssued: map['qty_issued'] as int,
            qtyReturned: map['qty_returned'] as int,
            unitSellingPrice: (map['unit_selling_price'] as num).toDouble(),
          ),
        );
  }

  return Ledger(
    nextIssuance: counter?['next_issuance'] as int? ?? 101,
    nextReceipt: counter?['next_receipt'] as int? ?? 1,
    nextOrder: counter?['next_order'] as int? ?? 1,
    items: [
      for (final row in items)
        CatalogRow(
          id: row[0] as String,
          title: row[1] as String,
          category: row[2] as String,
          language: row[3] as String?,
          bookSize: row[4] as String?,
          costPrice: (row[5] as num).toDouble(),
          sellingPrice: (row[6] as num).toDouble(),
          availableStock: row[7] as int,
          issuedOutStock: row[8] as int,
          lowStockThreshold: row[9] as int,
        ),
    ],
    orders: [
      for (final row in orders)
        () {
          final map = row.toColumnMap();
          return OrderRow(
            id: map['id'] as String,
            supplierName: map['supplier_name'] as String,
            orderDate: map['order_date'] as DateTime,
            receivedDate: map['received_date'] as DateTime?,
            status: map['status'] as String,
            items: linesByOrder[map['id']] ?? const [],
          );
        }(),
    ],
    devotees: [
      for (final row in devotees)
        () {
          final map = row.toColumnMap();
          return DevoteeRow(
            id: map['id'] as String,
            fullName: map['full_name'] as String,
            phoneNumber: map['phone_number'] as String,
            groupOrCounselor: map['group_or_counselor'] as String?,
            isBlacklisted: map['is_blacklisted'] as bool,
            blacklistReason: map['blacklist_reason'] as String?,
            totalBooksTaken: map['total_books_taken'] as int,
            totalBooksReturned: map['total_books_returned'] as int,
            currentPendingDue: (map['current_pending_due'] as num).toDouble(),
          );
        }(),
    ],
    issuances: [
      for (final row in issuances)
        () {
          final map = row.toColumnMap();
          return IssuanceRow(
            id: map['id'] as String,
            devoteeId: map['devotee_id'] as String,
            devoteeName: map['devotee_name'] as String,
            devoteePhone: map['devotee_phone'] as String,
            issuedByCoordinatorName: map['issued_by'] as String,
            issuedAt: map['issued_at'] as DateTime,
            items: linesByIssuance[map['id']] ?? const [],
            grossAmount: (map['gross_amount'] as num).toDouble(),
            returnedValue: (map['returned_value'] as num).toDouble(),
            netPayable: (map['net_payable'] as num).toDouble(),
            totalPaid: (map['total_paid'] as num).toDouble(),
            remainingBalance: (map['remaining_balance'] as num).toDouble(),
            status: map['status'] as String,
          );
        }(),
    ],
    payments: [
      for (final row in payments)
        () {
          final map = row.toColumnMap();
          final raw = map['returned_items'];
          final decoded = raw is String
              ? jsonDecode(raw) as List
              : raw is List
                  ? raw
                  : <Object?>[];
          return PaymentRow(
            id: map['id'] as String,
            receiptNumber: map['receipt_number'] as String,
            issuanceId: map['issuance_id'] as String,
            devoteeId: map['devotee_id'] as String,
            devoteeName: map['devotee_name'] as String,
            devoteePhone: map['devotee_phone'] as String,
            returnedItemsSnapshot: [
              for (final item in decoded) Map<String, Object?>.from(item as Map),
            ],
            grossAmount: (map['gross_amount'] as num).toDouble(),
            returnedValue: (map['returned_value'] as num).toDouble(),
            netPayable: (map['net_payable'] as num).toDouble(),
            amountPaid: (map['amount_paid'] as num).toDouble(),
            previousPaidTotal: (map['previous_paid_total'] as num).toDouble(),
            balanceAfterPayment: (map['balance_after_payment'] as num).toDouble(),
            paymentMode: map['payment_mode'] as String,
            transactionRef: map['transaction_ref'] as String?,
            collectedByCoordinatorName: map['collected_by'] as String,
            paidAt: map['paid_at'] as DateTime,
            requestId: map['request_id'] as String?,
          );
        }(),
    ],
  );
}

Future<void> _save(Session session, Ledger ledger) async {
  await session.execute('delete from settlement_payments');
  await session.execute('delete from issuance_line_items');
  await session.execute('delete from issuance_records');
  await session.execute('delete from stock_order_items');
  await session.execute('delete from stock_orders');
  await session.execute('delete from devotees');
  await session.execute('delete from catalog_items');
  await session.execute('delete from counters');
  await session.execute(
    Sql.named(
      'insert into counters (id, next_issuance, next_receipt, next_order) '
      'values (1, @issuance, @receipt, @order)',
    ),
    parameters: {
      'issuance': ledger.nextIssuance,
      'receipt': ledger.nextReceipt,
      'order': ledger.nextOrder,
    },
  );
  for (final item in ledger.items) {
    await session.execute(
      Sql.named(
        'insert into catalog_items (id, title, category, language, book_size, cost_price, '
        'selling_price, available_stock, issued_out_stock, low_stock_threshold) '
        'values (@id, @title, @category, @language, @bookSize, @cost, @sell, @available, @out, @low)',
      ),
      parameters: {
        'id': item.id,
        'title': item.title,
        'category': item.category,
        'language': item.language,
        'bookSize': item.bookSize,
        'cost': item.costPrice,
        'sell': item.sellingPrice,
        'available': item.availableStock,
        'out': item.issuedOutStock,
        'low': item.lowStockThreshold,
      },
    );
  }
  for (final devotee in ledger.devotees) {
    await session.execute(
      Sql.named(
        'insert into devotees (id, full_name, phone_number, group_or_counselor, is_blacklisted, '
        'blacklist_reason, total_books_taken, total_books_returned, current_pending_due) '
        'values (@id, @name, @phone, @group, @blacklisted, @reason, @taken, @returned, @due)',
      ),
      parameters: {
        'id': devotee.id,
        'name': devotee.fullName,
        'phone': devotee.phoneNumber,
        'group': devotee.groupOrCounselor,
        'blacklisted': devotee.isBlacklisted,
        'reason': devotee.blacklistReason,
        'taken': devotee.totalBooksTaken,
        'returned': devotee.totalBooksReturned,
        'due': devotee.currentPendingDue,
      },
    );
  }
  for (final order in ledger.orders) {
    await session.execute(
      Sql.named(
        'insert into stock_orders (id, supplier_name, order_date, received_date, status) '
        'values (@id, @supplier, @ordered, @received, @status)',
      ),
      parameters: {
        'id': order.id,
        'supplier': order.supplierName,
        'ordered': order.orderDate,
        'received': order.receivedDate,
        'status': order.status,
      },
    );
    for (final line in order.items) {
      await session.execute(
        Sql.named(
          'insert into stock_order_items (order_id, item_id, item_title, quantity, unit_cost_price) '
          'values (@orderId, @itemId, @title, @qty, @cost)',
        ),
        parameters: {
          'orderId': order.id,
          'itemId': line.itemId,
          'title': line.itemTitle,
          'qty': line.quantity,
          'cost': line.unitCostPrice,
        },
      );
    }
  }
  for (final issuance in ledger.issuances) {
    await session.execute(
      Sql.named(
        'insert into issuance_records (id, devotee_id, devotee_name, devotee_phone, issued_by, '
        'issued_at, gross_amount, returned_value, net_payable, total_paid, remaining_balance, status) '
        'values (@id, @devoteeId, @name, @phone, @by, @at, @gross, @returned, @net, @paid, @balance, @status)',
      ),
      parameters: {
        'id': issuance.id,
        'devoteeId': issuance.devoteeId,
        'name': issuance.devoteeName,
        'phone': issuance.devoteePhone,
        'by': issuance.issuedByCoordinatorName,
        'at': issuance.issuedAt,
        'gross': issuance.grossAmount,
        'returned': issuance.returnedValue,
        'net': issuance.netPayable,
        'paid': issuance.totalPaid,
        'balance': issuance.remainingBalance,
        'status': issuance.status,
      },
    );
    for (final line in issuance.items) {
      await session.execute(
        Sql.named(
          'insert into issuance_line_items (issuance_id, item_id, title, language, category, '
          'qty_issued, qty_returned, unit_selling_price) '
          'values (@issuanceId, @itemId, @title, @language, @category, @issued, @returned, @price)',
        ),
        parameters: {
          'issuanceId': issuance.id,
          'itemId': line.itemId,
          'title': line.title,
          'language': line.language,
          'category': line.category,
          'issued': line.qtyIssued,
          'returned': line.qtyReturned,
          'price': line.unitSellingPrice,
        },
      );
    }
  }
  for (final payment in ledger.payments) {
    await session.execute(
      Sql.named(
        'insert into settlement_payments (id, receipt_number, issuance_id, devotee_id, devotee_name, '
        'devotee_phone, returned_items, gross_amount, returned_value, net_payable, amount_paid, '
        'previous_paid_total, balance_after_payment, payment_mode, transaction_ref, collected_by, paid_at, '
        'request_id) '
        'values (@id, @receipt, @issuanceId, @devoteeId, @name, @phone, cast(@items as jsonb), '
        '@gross, @returned, @net, @paid, @previous, @balance, @mode, @ref, @by, @at, @requestId)',
      ),
      parameters: {
        'id': payment.id,
        'receipt': payment.receiptNumber,
        'issuanceId': payment.issuanceId,
        'devoteeId': payment.devoteeId,
        'name': payment.devoteeName,
        'phone': payment.devoteePhone,
        'items': jsonEncode(payment.returnedItemsSnapshot),
        'gross': payment.grossAmount,
        'returned': payment.returnedValue,
        'net': payment.netPayable,
        'paid': payment.amountPaid,
        'previous': payment.previousPaidTotal,
        'balance': payment.balanceAfterPayment,
        'mode': payment.paymentMode,
        'ref': payment.transactionRef,
        'by': payment.collectedByCoordinatorName,
        'at': payment.paidAt,
        'requestId': payment.requestId,
      },
    );
  }
}

const _schema = [
  '''
create table if not exists counters (
  id int primary key,
  next_issuance int not null,
  next_receipt int not null,
  next_order int not null
)
''',
  '''
create table if not exists catalog_items (
  id text primary key,
  title text not null,
  category text not null,
  language text,
  book_size text,
  cost_price double precision not null,
  selling_price double precision not null,
  available_stock int not null,
  issued_out_stock int not null,
  low_stock_threshold int not null
)
''',
  '''
create table if not exists devotees (
  id text primary key,
  full_name text not null,
  phone_number text not null,
  group_or_counselor text,
  is_blacklisted boolean not null,
  blacklist_reason text,
  total_books_taken int not null,
  total_books_returned int not null,
  current_pending_due double precision not null
)
''',
  '''
create table if not exists stock_orders (
  id text primary key,
  supplier_name text not null,
  order_date timestamptz not null,
  received_date timestamptz,
  status text not null
)
''',
  '''
create table if not exists stock_order_items (
  id bigserial primary key,
  order_id text not null,
  item_id text not null,
  item_title text not null,
  quantity int not null,
  unit_cost_price double precision not null
)
''',
  '''
create table if not exists issuance_records (
  id text primary key,
  devotee_id text not null,
  devotee_name text not null,
  devotee_phone text not null,
  issued_by text not null,
  issued_at timestamptz not null,
  gross_amount double precision not null,
  returned_value double precision not null,
  net_payable double precision not null,
  total_paid double precision not null,
  remaining_balance double precision not null,
  status text not null
)
''',
  '''
create table if not exists issuance_line_items (
  id bigserial primary key,
  issuance_id text not null,
  item_id text not null,
  title text not null,
  language text,
  category text not null,
  qty_issued int not null,
  qty_returned int not null,
  unit_selling_price double precision not null
)
''',
  '''
create table if not exists settlement_payments (
  id text primary key,
  receipt_number text not null,
  issuance_id text not null,
  devotee_id text not null,
  devotee_name text not null,
  devotee_phone text not null,
  returned_items jsonb not null,
  gross_amount double precision not null,
  returned_value double precision not null,
  net_payable double precision not null,
  amount_paid double precision not null,
  previous_paid_total double precision not null,
  balance_after_payment double precision not null,
  payment_mode text not null,
  transaction_ref text,
  collected_by text not null,
  paid_at timestamptz not null
)
''',
  'alter table settlement_payments add column if not exists request_id text',
  '''
create table if not exists sessions (
  token text primary key,
  role text not null,
  name text not null,
  created_at timestamptz not null default now()
)
''',
  'alter table sessions add column if not exists email text',
  '''
create table if not exists users (
  id text primary key,
  email text unique not null,
  name text not null,
  role text not null,
  pin_hash text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
)
''',
  "delete from sessions where created_at < now() - interval '7 days'",
];
