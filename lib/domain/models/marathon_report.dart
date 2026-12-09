import '../../core/constants/enums.dart';
import 'devotee.dart';

class LanguageTotal {
  const LanguageTotal({
    required this.language,
    required this.books,
    required this.value,
  });

  final String language;
  final int books;
  final double value;
}

class DistributorTotal {
  const DistributorTotal({
    required this.devotee,
    required this.netBooks,
    required this.value,
  });

  final Devotee devotee;
  final int netBooks;
  final double value;
}

class MarathonReport {
  const MarathonReport({
    required this.netBooks,
    required this.laxmiCollected,
    required this.pendingCredit,
    required this.languages,
    required this.sizeCounts,
    required this.giftCount,
    required this.leaderboard,
    required this.defaulters,
  });

  final int netBooks;
  final double laxmiCollected;
  final double pendingCredit;
  final List<LanguageTotal> languages;
  final Map<BookSize, int> sizeCounts;
  final int giftCount;
  final List<DistributorTotal> leaderboard;
  final List<Devotee> defaulters;
}

class SettlementPreview {
  const SettlementPreview({
    required this.returnedValue,
    required this.netPayable,
    required this.previousPaid,
    required this.remainingBalance,
    this.error,
  });

  final double returnedValue;
  final double netPayable;
  final double previousPaid;
  final double remainingBalance;
  final String? error;

  bool get isValid => error == null;
}
