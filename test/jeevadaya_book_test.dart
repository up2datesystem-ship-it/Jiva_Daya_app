import 'package:flutter_test/flutter_test.dart';

import 'package:jeevadaya_app/core/constants/enums.dart';
import 'package:jeevadaya_app/data/repositories/in_memory_repository.dart';
import 'package:jeevadaya_app/data/repositories/seed_data.dart';
import 'package:jeevadaya_app/domain/jeevadaya_exception.dart';
import 'package:jeevadaya_app/domain/models/cart_line.dart';

void main() {
  test('blacklisted devotee cannot take books', () {
    final book = seededRepository();
    expect(
      () => book.issue(
        devoteeId: 'd5',
        coordinatorName: 'Counter Seva',
        lines: const [CartLine(itemId: 'bg-kn', qty: 1)],
      ),
      throwsA(isA<JeevadayaException>()),
    );
    expect(book.items.firstWhere((item) => item.id == 'bg-kn').availableStock, 40);
  });

  test('issue reduces stock and rejects quantity above stock', () {
    final book = seededRepository();
    final record = book.issue(
      devoteeId: 'd2',
      coordinatorName: 'Counter Seva',
      lines: const [CartLine(itemId: 'bg-en', qty: 1)],
    );
    expect(record.status, IssuanceStatus.issuedUnpaid);
    expect(record.remainingBalance, 350);
    expect(book.items.firstWhere((item) => item.id == 'bg-en').availableStock, 24);
    expect(
      book.devotees.firstWhere((devotee) => devotee.id == 'd2').currentPendingDue,
      350,
    );
    expect(
      () => book.issue(
        devoteeId: 'd2',
        coordinatorName: 'Counter Seva',
        lines: const [CartLine(itemId: 'bg-hi', qty: 9)],
      ),
      throwsA(isA<JeevadayaException>()),
    );
  });

  test('return restocks, partial payment is capped, and a full return can clear', () {
    final book = seededRepository();
    final record = book.issue(
      devoteeId: 'd3',
      coordinatorName: 'Counter Seva',
      lines: const [CartLine(itemId: 'bg-kn', qty: 2)],
    );
    expect(
      () => book.settle(
        issuanceId: record.id,
        coordinatorName: 'Counter Seva',
        returnedQty: const {},
        amountPaid: 600,
        paymentMode: PaymentMode.cash,
      ),
      throwsA(isA<JeevadayaException>()),
    );
    final payment = book.settle(
      issuanceId: record.id,
      coordinatorName: 'Counter Seva',
      returnedQty: const {'bg-kn': 1},
      amountPaid: 100,
      paymentMode: PaymentMode.upi,
      transactionRef: 'UPI123',
    );
    expect(payment.balanceAfterPayment, 150);
    expect(book.items.firstWhere((item) => item.id == 'bg-kn').availableStock, 39);
    final cleared = book.settle(
      issuanceId: record.id,
      coordinatorName: 'Counter Seva',
      returnedQty: const {'bg-kn': 1},
      amountPaid: 0,
      paymentMode: PaymentMode.cash,
    );
    expect(cleared.balanceAfterPayment, 0);
    expect(
      book.issuances.firstWhere((row) => row.id == record.id).status,
      IssuanceStatus.settled,
    );
  });

  test('receiving a purchase order adds stock and updates cost', () {
    final book = InMemoryRepository(seedData());
    book.receiveOrder('PO-2026-001');
    final item = book.items.firstWhere((row) => row.id == 'bg-en');
    expect(item.availableStock, 45);
    expect(item.costPrice, 175);
    expect(book.orders.single.status, OrderStatus.received);
  });

  test('first receipt keeps its own returned value after a later return', () {
    final book = seededRepository();
    final record = book.issue(
      devoteeId: 'd3',
      coordinatorName: 'Counter Seva',
      lines: const [CartLine(itemId: 'bg-kn', qty: 2)],
    );
    final first = book.settle(
      issuanceId: record.id,
      coordinatorName: 'Counter Seva',
      returnedQty: const {'bg-kn': 1},
      amountPaid: 100,
      paymentMode: PaymentMode.cash,
    );
    book.settle(
      issuanceId: record.id,
      coordinatorName: 'Counter Seva',
      returnedQty: const {'bg-kn': 1},
      amountPaid: 0,
      paymentMode: PaymentMode.cash,
    );
    final saved = book.payments.firstWhere((row) => row.id == first.id);
    expect(saved.grossAmount, 500);
    expect(saved.returnedValue, 250);
    expect(saved.netPayable, 250);
    expect(book.payments.last.returnedValue, 500);
  });

  test('devotee phone must be 10 digits and csv quotes names', () {
    final book = seededRepository();
    expect(
      () => book.addDevotee(fullName: 'Gopal', phoneNumber: '12345'),
      throwsA(isA<JeevadayaException>()),
    );
    book.addDevotee(fullName: 'Gopal Das', phoneNumber: '9812345678');
    expect(
      () => book.addDevotee(fullName: 'Duplicate Gopal', phoneNumber: '9812345678'),
      throwsA(isA<JeevadayaException>()),
    );
    book.updateDevotee(
      id: 'd1',
      fullName: 'Ravi "Kumar", Jr',
      phoneNumber: '9845012345',
    );
    final csv = book.reportCsv(from: DateTime(2026), to: DateTime(2026, 12, 31));
    expect(csv, contains('"Ravi ""Kumar"", Jr"'));
  });
}
