import 'package:intl/intl.dart';

import '../constants/enums.dart';

final _uiMoney = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 2,
);

// shortcut: built-in PDF fonts have no rupee glyph, bundle a TTF to print ₹.
final _pdfMoney = NumberFormat.currency(
  locale: 'en_IN',
  symbol: 'Rs. ',
  decimalDigits: 2,
);

final _dateTime = DateFormat('d MMM y, h:mm a');
final _date = DateFormat('d MMM y');

String inr(double value) => _uiMoney.format(value);

String inrPdf(double value) => _pdfMoney.format(value);

String formatDateTime(DateTime value) => _dateTime.format(value);

String formatDate(DateTime value) => _date.format(value);

double roundMoney(double value) => (value * 100).round() / 100;

String bookSizeLabel(BookSize size) => switch (size) {
      BookSize.mahaBig => 'Maha-Big',
      BookSize.big => 'Big',
      BookSize.medium => 'Medium',
      BookSize.small => 'Small',
    };

String categoryLabel(ItemCategory category) => switch (category) {
      ItemCategory.book => 'Book',
      ItemCategory.gift => 'Gift',
    };

String issuanceStatusLabel(IssuanceStatus status) => switch (status) {
      IssuanceStatus.issuedUnpaid => 'ISSUED - UNPAID',
      IssuanceStatus.partiallyPaid => 'PARTIALLY PAID',
      IssuanceStatus.settled => 'SETTLED',
    };

String paymentModeLabel(PaymentMode mode) => switch (mode) {
      PaymentMode.cash => 'Cash',
      PaymentMode.upi => 'UPI',
      PaymentMode.bankTransfer => 'Bank Transfer',
    };

String roleLabel(UserRole role) => switch (role) {
      UserRole.admin => 'Admin / Stock Incharge',
      UserRole.coordinator => 'Coordinator',
    };
