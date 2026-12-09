import '../../core/constants/enums.dart';
import '../../domain/models/catalog_item.dart';
import '../../domain/models/devotee.dart';
import '../../domain/models/issuance_record.dart';
import '../../domain/models/stock_order.dart';
import '../jeevadaya_data.dart';

JeevadayaData seedData() {
  return JeevadayaData(
    nextIssuance: 102,
    nextReceipt: 1,
    nextOrder: 2,
    items: const [
      CatalogItem(
        id: 'bg-kn',
        title: 'Bhagavad-gita As It Is',
        category: ItemCategory.book,
        language: 'Kannada',
        bookSize: BookSize.big,
        costPrice: 120,
        sellingPrice: 250,
        availableStock: 40,
        issuedOutStock: 2,
      ),
      CatalogItem(
        id: 'bg-en',
        title: 'Bhagavad-gita As It Is',
        category: ItemCategory.book,
        language: 'English',
        bookSize: BookSize.mahaBig,
        costPrice: 180,
        sellingPrice: 350,
        availableStock: 25,
        issuedOutStock: 0,
      ),
      CatalogItem(
        id: 'bg-hi',
        title: 'Bhagavad-gita As It Is',
        category: ItemCategory.book,
        language: 'Hindi',
        bookSize: BookSize.medium,
        costPrice: 70,
        sellingPrice: 150,
        availableStock: 8,
        issuedOutStock: 0,
      ),
      CatalogItem(
        id: 'ssr-en',
        title: 'Science of Self-Realization',
        category: ItemCategory.book,
        language: 'English',
        bookSize: BookSize.small,
        costPrice: 20,
        sellingPrice: 40,
        availableStock: 60,
        issuedOutStock: 0,
      ),
      CatalogItem(
        id: 'bbd-hi',
        title: 'Beyond Birth and Death',
        category: ItemCategory.book,
        language: 'Hindi',
        bookSize: BookSize.small,
        costPrice: 8,
        sellingPrice: 20,
        availableStock: 30,
        issuedOutStock: 0,
      ),
      CatalogItem(
        id: 'japa',
        title: 'Japa Bead Bag',
        category: ItemCategory.gift,
        costPrice: 30,
        sellingPrice: 80,
        availableStock: 15,
        issuedOutStock: 0,
      ),
    ],
    devotees: const [
      Devotee(
        id: 'd1',
        fullName: 'Ravi Kumar',
        phoneNumber: '9845012345',
        groupOrCounselor: 'Yuga Dharma',
        totalBooksTaken: 2,
        currentPendingDue: 500,
      ),
      Devotee(
        id: 'd2',
        fullName: 'Meera Sharma',
        phoneNumber: '9845098765',
        groupOrCounselor: 'Bhakti Vriksha',
      ),
      Devotee(
        id: 'd3',
        fullName: 'Suresh Patel',
        phoneNumber: '9900011122',
        groupOrCounselor: 'Congregation',
      ),
      Devotee(
        id: 'd4',
        fullName: 'Ananya Rao',
        phoneNumber: '9900033344',
      ),
      Devotee(
        id: 'd5',
        fullName: 'Kiran Das',
        phoneNumber: '9800000001',
        groupOrCounselor: 'Temple Store',
        isBlacklisted: true,
        blacklistReason: 'Repeated non-settlement of credit beyond 90 days',
      ),
    ],
    issuances: [
      IssuanceRecord(
        id: 'ISS-2026-0101',
        devoteeId: 'd1',
        devoteeName: 'Ravi Kumar',
        devoteePhone: '9845012345',
        issuedByCoordinatorName: 'Counter Seva',
        issuedAt: DateTime(2026, 12, 1, 11, 30),
        items: const [
          IssuanceLineItem(
            itemId: 'bg-kn',
            title: 'Bhagavad-gita As It Is',
            language: 'Kannada',
            category: ItemCategory.book,
            qtyIssued: 2,
            unitSellingPrice: 250,
          ),
        ],
        grossAmount: 500,
        returnedValue: 0,
        netPayable: 500,
        totalPaid: 0,
        remainingBalance: 500,
        status: IssuanceStatus.issuedUnpaid,
      ),
    ],
    payments: const [],
    orders: [
      StockOrder(
        id: 'PO-2026-001',
        supplierName: 'BBT Mumbai',
        orderDate: DateTime(2026, 12, 3),
        status: OrderStatus.ordered,
        items: const [
          StockOrderItem(
            itemId: 'bg-en',
            itemTitle: 'Bhagavad-gita As It Is',
            quantity: 20,
            unitCostPrice: 175,
          ),
        ],
      ),
    ],
  );
}
