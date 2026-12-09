import 'package:jeevadaya_server/ledger.dart';
import 'package:test/test.dart';

void main() {
  test('rejects a PIN that does not match the role', () {
    expect(
      () => login(role: 'admin', pin: '2222'),
      throwsA(isA<ApiException>().having((error) => error.status, 'status', 401)),
    );
  });

  test('blocks a blacklisted devotee and quantity above stock', () {
    final ledger = Ledger.empty()
      ..items = [
        const CatalogRow(
          id: 'bg-kn',
          title: 'Bhagavad-gita As It Is',
          category: 'book',
          language: 'Kannada',
          bookSize: 'big',
          costPrice: 120,
          sellingPrice: 250,
          availableStock: 2,
          issuedOutStock: 0,
        ),
      ]
      ..devotees = [
        const DevoteeRow(
          id: 'd5',
          fullName: 'Kiran Das',
          phoneNumber: '9800000001',
          isBlacklisted: true,
          blacklistReason: 'Repeated non-settlement',
        ),
        const DevoteeRow(id: 'd2', fullName: 'Meera Sharma', phoneNumber: '9845098765'),
      ];

    expect(
      () => ledger.issue(
        devoteeId: 'd5',
        coordinatorName: 'Counter Seva',
        lines: const [CartLine(itemId: 'bg-kn', qty: 1)],
      ),
      throwsA(isA<ApiException>()),
    );
    expect(ledger.items.single.availableStock, 2);
    expect(
      () => ledger.issue(
        devoteeId: 'd2',
        coordinatorName: 'Counter Seva',
        lines: const [CartLine(itemId: 'bg-kn', qty: 3)],
      ),
      throwsA(isA<ApiException>()),
    );
  });

  test('rejects a payment above the remaining balance', () {
    final ledger = Ledger.empty()
      ..items = [
        const CatalogRow(
          id: 'bg-en',
          title: 'Bhagavad-gita As It Is',
          category: 'book',
          language: 'English',
          bookSize: 'mahaBig',
          costPrice: 180,
          sellingPrice: 350,
          availableStock: 5,
          issuedOutStock: 0,
        ),
      ]
      ..devotees = [
        const DevoteeRow(id: 'd2', fullName: 'Meera Sharma', phoneNumber: '9845098765'),
      ];
    final record = ledger.issue(
      devoteeId: 'd2',
      coordinatorName: 'Counter Seva',
      lines: const [CartLine(itemId: 'bg-en', qty: 1)],
    );
    expect(
      () => ledger.settle(
        issuanceId: record.id,
        coordinatorName: 'Counter Seva',
        returnedQty: const {},
        amountPaid: 400,
        paymentMode: 'cash',
      ),
      throwsA(isA<ApiException>()),
    );
    expect(ledger.payments, isEmpty);
  });
}
