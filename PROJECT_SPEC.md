# Software Requirements Specification: ISKCON Jeevadaya Marathon App

## 1. Exact Data Models (`lib/domain/models/`)

### `CatalogItem`
- `id` (String)
- `title` (String) — e.g., "Bhagavad-gita As It Is", "Krishna Book", "Japa Bead Bag"
- `category` (`ItemCategory`: `book`, `gift`)
- `language` (String?) — e.g., "Kannada", "English", "Hindi", "Marathi", "Telugu" (required for books, null for gifts)
- `bookSize` (`BookSize?`: `mahaBig`, `big`, `medium`, `small`) — required for books, null for gifts
- `costPrice` (double) — visible ONLY to `admin`
- `sellingPrice` (double) — visible to both `admin` and `coordinator`
- `availableStock` (int) — stock currently in hand
- `issuedOutStock` (int) — stock currently out on credit with devotees
- `lowStockThreshold` (int) — default `10`

### `StockOrder` (Purchase Order & Stock Intake)
- `id` (String) — e.g., "PO-2026-001"
- `supplierName` (String) — e.g., "BBT Mumbai", "Temple Store"
- `orderDate` (DateTime)
- `receivedDate` (DateTime?)
- `status` (`OrderStatus`: `ordered`, `received`)
- `items` (List<`StockOrderItem`>: `itemId`, `itemTitle`, `quantity`, `unitCostPrice`)
- **Rule:** Marking an order as `received` atomically adds `quantity` to `CatalogItem.availableStock` and updates `costPrice` if changed.

### `Devotee` (Distributor / Dealer)
- `id` (String)
- `fullName` (String)
- `phoneNumber` (String) — 10-digit mobile for WhatsApp receipt sharing
- `groupOrCounselor` (String?)
- `isBlacklisted` (bool) — default `false`
- `blacklistReason` (String?) — mandatory when `isBlacklisted == true`
- `totalBooksTaken` (int)
- `totalBooksReturned` (int)
- `currentPendingDue` (double) — computed live from unpaid/partially paid issuances

### `IssuanceRecord` (Stage 1: Credit Issuance)
- `id` (String) — e.g., "ISS-2026-0101"
- `devoteeId` (String)
- `devoteeName` (String)
- `devoteePhone` (String)
- `issuedByCoordinatorName` (String)
- `issuedAt` (DateTime)
- `items` (List<`IssuanceLineItem`>: `itemId`, `title`, `language`, `category`, `qtyIssued`, `qtyReturned`, `unitSellingPrice`)
- `grossAmount` (double) — `sum(qtyIssued * unitSellingPrice)`
- `returnedValue` (double) — `sum(qtyReturned * unitSellingPrice)`
- `netPayable` (double) — `grossAmount - returnedValue`
- `totalPaid` (double) — sum of all `SettlementPayment.amountPaid` for this issuance
- `remainingBalance` (double) — `netPayable - totalPaid`
- `status` (`IssuanceStatus`: `issuedUnpaid`, `partiallyPaid`, `settled`)

### `SettlementPayment` (Stage 2: Payment & Acknowledgment Receipt)
- `id` (String)
- `receiptNumber` (String) — e.g., "ACK-2026-0042"
- `issuanceId` (String)
- `devoteeId` (String)
- `devoteeName` (String)
- `devoteePhone` (String)
- `returnedItemsSnapshot` (List<`ReturnedItemSummary`>) — items returned during this settlement visit
- `amountPaid` (double)
- `previousPaidTotal` (double)
- `balanceAfterPayment` (double)
- `paymentMode` (`PaymentMode`: `cash`, `upi`, `bankTransfer`)
- `transactionRef` (String?) — optional UPI ref / remark
- `collectedByCoordinatorName` (String)
- `paidAt` (DateTime)

---

## 2. Screen & Feature Specifications

### Screen 1: Login & Role Switcher
- Clean role selector for demo/testing (`Admin / Stock Incharge` vs `Coordinator`) + PIN/credential login.

### Screen 2: Dashboard
- KPI Summary Cards:
  - Total Net Books Distributed (`issued - returned`)
  - Total Laxmi Collected (`₹`)
  - Total Pending Credit (`₹`)
  - Low Stock Items Count
- Quick Action Buttons: `Issue Books (Credit)` and `Settle Payment`.
- Recent Activity Feed (latest issuances & settlements).

### Screen 3: Inventory & Purchase Orders
- Tabs: **Live Stock** | **Purchase Orders**
- Filters on Live Stock: Search bar, Category (`All`, `Books`, `Gifts`), Language dropdown (`All`, `Kannada`, `English`, `Hindi`, `Marathi`).
- Admin actions: `+ Add Catalog Item`, `Edit Stock/Price`, `+ Place Purchase Order`, and `Mark Order Received` button on pending orders.

### Screen 4: Devotee Directory & Blacklist
- Search by name or phone.
- Shows each devotee's `currentPendingDue` badge and `BLACKLISTED` warning pill.
- Admin toggle switch on Devotee Detail sheet to Blacklist / Unblacklist with reason input.
- Complete history tab per devotee showing all their `IssuanceRecord`s and `SettlementPayment` receipts (with re-download/re-share buttons).

### Screen 5: Credit Issuance Flow (`ISSUED - UNPAID`)
1. Select Devotee from dropdown/search.
   - **If `isBlacklisted == true`:** Show red alert card with `blacklistReason` and disable "Proceed".
2. Add Books/Gifts to Cart (validates `qty <= availableStock`).
3. Review Cart & Confirm Issuance.
4. Automatically transitions to **Issuance Slip Preview Screen**:
   - Displays formatted PDF preview with header *"ISKCON Jeevadaya Department - Book Issuance Challan"*, stamp `ISSUED - UNPAID`, itemized table, and total payable.
   - Action buttons: **Download PDF** (saves to device Downloads) and **Forward to Devotee** (opens share sheet with devotee's name/phone summary + PDF attachment).

### Screen 6: Settlement & Acknowledgment Receipt Flow
1. Select Devotee with active unpaid/partially paid issuances (or select specific `IssuanceRecord`).
2. Step A — **Unsold Returns (Optional):** Enter returned quantities per item (validates `qtyReturned <= qtyIssued - alreadyReturned`). Live-recalculates `returnedValue`, `netPayable`, and `remainingBalance`.
3. Step B — **Payment Entry:** Enter `amountPaid` (quick button for "Full Balance"), select `paymentMode` (`Cash`, `UPI`, `Bank Transfer`), optional `transactionRef`.
4. Confirm Settlement → Automatically opens **Payment Acknowledgment Receipt Screen**:
   - Displays formatted PDF preview (`ACK-2026-XXXX`) with header *"ISKCON Jeevadaya Department - Payment Acknowledgment Receipt"*, status stamp (`CLEARED / SETTLED` if balance == 0, else `PARTIALLY PAID`), full financial breakdown (Gross Issued, Less Returns, Previous Paid, Paid Today, Balance Due), and Coordinator signature/timestamp.
   - Action buttons: **Download Receipt** and **Forward to Devotee (WhatsApp)**.

### Screen 7: Marathon Statistics & Reports (Admin Only)
- Date range filter + Marathon summary cards.
- **Language-wise Distribution Table** (Language | Books Distributed | Value).
- **BBT Book Category Breakdown** (`Maha-Big`, `Big`, `Medium`, `Small`, `Gifts`).
- **Top Distributors Leaderboard** & **Pending Credit / Defaulter Report**.
- Export buttons: **Export PDF Report** and **Export CSV**.

---

## 3. Hosting (Railway)

The Flutter app does not connect to the database. A **dart_frog** API in `server/` is deployed on Railway next to **PostgreSQL**. `DATABASE_URL` is set only on the API service. The app is configured with the API base URL.

JSON request and response fields use the same names as the models in section 1. Postgres tables mirror those entities:

| Table | Mirrors |
| --- | --- |
| `catalog_items` | `CatalogItem` |
| `stock_orders` + `stock_order_items` | `StockOrder` and its line items |
| `devotees` | `Devotee` |
| `issuance_records` + `issuance_line_items` | `IssuanceRecord` and its line items |
| `settlement_payments` | `SettlementPayment` (returned-item snapshot stored with the payment) |

Phase 1 repositories are in-memory or Drift so the UI works before the server exists. The later remote repositories are HTTP clients to this API. Screens and Riverpod providers stay on the abstract repositories either way.

Issuance and settlement writes must be atomic on the server: stock counts, devotee pending due, issuance status, and the payment row change together. The same guards apply as in the app: no issuance quantity above `availableStock`, no return above the remaining issued quantity, no payment above `remainingBalance`, and no new issuance when `isBlacklisted` is true.
