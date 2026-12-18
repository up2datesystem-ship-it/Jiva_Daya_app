import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/constants/enums.dart';
import '../../domain/jeevadaya_exception.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/cart_line.dart';
import '../../domain/models/catalog_item.dart';
import '../../domain/models/devotee.dart';
import '../../domain/models/issuance_record.dart';
import '../../domain/models/settlement_payment.dart';
import '../../domain/models/stock_order.dart';
import '../../domain/session.dart';
import '../jeevadaya_data.dart';

const String defaultApiBaseUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'https://jivadayaapp-production.up.railway.app',
);

class RemoteApiClient {
  RemoteApiClient({
    String baseUrl = defaultApiBaseUrl,
    http.Client? client,
  })  : baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), ''),
        _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  String? _token;

  void clearToken() => _token = null;

  Future<void> logout() async {
    final token = _token;
    _token = null;
    if (token == null) return;
    try {
      await _client
          .post(
            _uri('/logout'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      // Local session is already cleared; ignore network errors on sign-out.
    }
  }

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> _headers({bool jsonBody = false}) => {
        if (jsonBody) 'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<Object?> _send(
    String method,
    String path, {
    Object? body,
  }) async {
    final uri = _uri(path);
    final encoded = body == null ? null : jsonEncode(body);
    final headers = _headers(jsonBody: body != null);

    final http.Response res;
    try {
      res = await switch (method) {
        'GET' => _client.get(uri, headers: headers),
        'POST' => _client.post(uri, headers: headers, body: encoded),
        'PATCH' => _client.patch(uri, headers: headers, body: encoded),
        'PUT' => _client.put(uri, headers: headers, body: encoded),
        _ => throw ArgumentError('Unsupported HTTP method $method'),
      }
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw JeevadayaException('Server timed out. Please try again.');
    } on SocketException {
      throw JeevadayaException('Cannot reach server. Check your internet connection.');
    } on http.ClientException {
      throw JeevadayaException('Network error while connecting to server.');
    }

    Object? decoded;
    if (res.body.isNotEmpty) {
      try {
        decoded = jsonDecode(res.body);
      } catch (_) {
        decoded = null;
      }
    }

    if (res.statusCode < 200 || res.statusCode >= 300) {
      final msg = decoded is Map && decoded['message'] is String
          ? decoded['message'] as String
          : 'Request failed (${res.statusCode}).';
      throw JeevadayaException(msg);
    }
    return decoded;
  }

  Future<Session> login({required UserRole role, required String pin}) async {
    final raw = await _send(
      'POST',
      '/login',
      body: {'role': role.name, 'pin': pin},
    ) as Map<String, dynamic>;
    _token = raw['token'] as String?;
    return Session(
      role: raw['role'] == 'admin' ? UserRole.admin : UserRole.coordinator,
      name: raw['name'] as String? ??
          (role == UserRole.admin ? 'Stock Incharge' : 'Counter Seva'),
      email: raw['email'] as String? ?? '',
    );
  }

  Future<Session> loginByEmail({
    required String email,
    required String pin,
  }) async {
    final raw = await _send(
      'POST',
      '/login',
      body: {'email': email.trim().toLowerCase(), 'pin': pin},
    ) as Map<String, dynamic>;
    _token = raw['token'] as String?;
    final roleStr = raw['role'] as String? ?? 'coordinator';
    return Session(
      role: roleStr == 'admin' ? UserRole.admin : UserRole.coordinator,
      name: raw['name'] as String? ?? email.trim(),
      email: raw['email'] as String? ?? email.trim().toLowerCase(),
    );
  }

  Future<List<AppUser>> fetchUsers() async {
    final raw = await _send('GET', '/users') as List;
    return [
      for (final item in raw)
        AppUser.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  Future<AppUser> createUser({
    required String email,
    required String name,
    required UserRole role,
    required String pin,
  }) async {
    final raw = await _send(
      'POST',
      '/users',
      body: {
        'email': email.trim().toLowerCase(),
        'name': name.trim(),
        'role': role.name,
        'pin': pin.trim(),
      },
    ) as Map<String, dynamic>;
    return AppUser.fromJson(raw);
  }

  Future<AppUser> updateUser({
    required String id,
    String? name,
    UserRole? role,
    bool? isActive,
    String? pin,
  }) async {
    final raw = await _send(
      'PATCH',
      '/users/$id',
      body: {
        if (name != null) 'name': name.trim(),
        if (role != null) 'role': role.name,
        if (isActive != null) 'isActive': isActive,
        if (pin != null && pin.trim().isNotEmpty) 'pin': pin.trim(),
      },
    ) as Map<String, dynamic>;
    return AppUser.fromJson(raw);
  }

  Future<JeevadayaData> fetchAll(Session session) async {
    final results = await Future.wait<Object?>([
      _send('GET', '/catalog'),
      _send('GET', '/orders'),
      _send('GET', '/devotees'),
      _send('GET', '/issuances'),
      _send('GET', '/settlements'),
    ]);

    final items = (results[0] as List)
        .map((e) => CatalogItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final orders = (results[1] as List)
        .map((e) => StockOrder.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final devotees = (results[2] as List)
        .map((e) => Devotee.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final issuances = (results[3] as List)
        .map((e) => IssuanceRecord.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final payments = (results[4] as List)
        .map((e) => SettlementPayment.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return JeevadayaData(
      items: items,
      orders: orders,
      devotees: devotees,
      issuances: issuances,
      payments: payments,
      nextIssuance: issuances.length + 101,
      nextReceipt: payments.length + 1,
      nextOrder: orders.length + 1,
      session: session,
    );
  }

  Future<CatalogItem> createItem(CatalogItem draft) async {
    final raw = await _send('POST', '/catalog', body: draft.toJson())
        as Map<String, dynamic>;
    return CatalogItem.fromJson(raw);
  }

  Future<void> updateStockAndPrice({
    required String itemId,
    required int availableStock,
    required double costPrice,
    required double sellingPrice,
  }) async {
    await _send(
      'PATCH',
      '/catalog/$itemId',
      body: {
        'availableStock': availableStock,
        'costPrice': costPrice,
        'sellingPrice': sellingPrice,
      },
    );
  }

  Future<StockOrder> placeOrder({
    required String supplierName,
    required List<StockOrderItem> items,
  }) async {
    final raw = await _send(
      'POST',
      '/orders',
      body: {
        'supplierName': supplierName,
        'items': [for (final line in items) line.toJson()],
      },
    ) as Map<String, dynamic>;
    return StockOrder.fromJson(raw);
  }

  Future<void> receiveOrder(String orderId) async {
    await _send('POST', '/orders/$orderId/receive');
  }

  Future<Devotee> addDevotee({
    required String fullName,
    required String phoneNumber,
    String? groupOrCounselor,
  }) async {
    final raw = await _send(
      'POST',
      '/devotees',
      body: {
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'groupOrCounselor': groupOrCounselor,
      },
    ) as Map<String, dynamic>;
    return Devotee.fromJson(raw);
  }

  Future<void> updateDevotee({
    required String id,
    required String fullName,
    required String phoneNumber,
    String? groupOrCounselor,
  }) async {
    await _send(
      'PATCH',
      '/devotees/$id',
      body: {
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'groupOrCounselor': groupOrCounselor,
      },
    );
  }

  Future<void> setBlacklist({
    required String devoteeId,
    required bool blacklisted,
    String? reason,
  }) async {
    await _send(
      'POST',
      '/devotees/$devoteeId/blacklist',
      body: {
        'blacklisted': blacklisted,
        'reason': reason,
      },
    );
  }

  Future<IssuanceRecord> issue({
    required String devoteeId,
    required String coordinatorName,
    required List<CartLine> lines,
  }) async {
    final raw = await _send(
      'POST',
      '/issuances',
      body: {
        'devoteeId': devoteeId,
        'coordinatorName': coordinatorName,
        'lines': [
          for (final line in lines) {'itemId': line.itemId, 'qty': line.qty},
        ],
      },
    ) as Map<String, dynamic>;
    return IssuanceRecord.fromJson(raw);
  }

  Future<SettlementPayment> settle({
    required String issuanceId,
    required String coordinatorName,
    required Map<String, int> returnedQty,
    required double amountPaid,
    required PaymentMode paymentMode,
    String? transactionRef,
    String? requestId,
  }) async {
    final raw = await _send(
      'POST',
      '/settlements',
      body: {
        'issuanceId': issuanceId,
        'coordinatorName': coordinatorName,
        'returnedQty': returnedQty,
        'amountPaid': amountPaid,
        'paymentMode': paymentMode.name,
        'transactionRef': transactionRef,
        'requestId': requestId,
      },
    ) as Map<String, dynamic>;
    return SettlementPayment.fromJson(raw);
  }
}
