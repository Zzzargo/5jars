import 'package:decimal/decimal.dart';
import 'package:five_jars_ultra/features/transactions/models/transaction_model.dart';
import 'package:five_jars_ultra/features/transactions/models/transaction_type.dart';

/// All transactions of one operation: one for each jar of an income, two for a
/// transfer, and a single one for the rest
class TransactionGroup {
  final List<TransactionModel> transactions;

  const TransactionGroup(this.transactions);

  /// Groups the transactions that share a correlation ID, in the same order
  static List<TransactionGroup> from(List<TransactionModel> transactions) {
    final groups = <String, List<TransactionModel>>{};
    for (final transaction in transactions) {
      groups.putIfAbsent(transaction.correlationId, () => []).add(transaction);
    }
    return groups.values.map(TransactionGroup.new).toList();
  }

  TransactionModel get _first => transactions.first;

  TransactionType get type => _first.type;

  DateTime get createdAt => _first.createdAt;

  bool get isTransfer =>
      type == TransactionType.transferOut || type == TransactionType.transferIn;

  /// False when only one of its jars is known, as in the history of a jar
  bool get isWholeTransfer => isTransfer && transactions.length == 2;

  /// The whole income or, as both sides of a transfer have the same amount,
  /// one of them
  Decimal get amount => isTransfer
      ? _first.amount
      : transactions.fold(Decimal.zero, (sum, t) => sum + t.amount);

  String get title {
    final description = _first.description?.trim() ?? '';

    return switch (type) {
      _ when description.isNotEmpty => description,
      TransactionType.incomeDistribution => 'Income',
      _ when isTransfer => 'Transfer',
      _ => type.displayName,
    };
  }

  /// The jars it changed
  String get jars {
    if (type == TransactionType.incomeDistribution && transactions.length > 1) {
      return 'Split across ${transactions.length} jars';
    }

    if (isWholeTransfer) {
      final from = transactions.firstWhere(
        (t) => t.type == TransactionType.transferOut,
      );
      final to = transactions.firstWhere(
        (t) => t.type == TransactionType.transferIn,
      );
      return '${from.jarName} to ${to.jarName}';
    }

    return switch (type) {
      TransactionType.transferOut => 'From ${_first.jarName}',
      TransactionType.transferIn => 'To ${_first.jarName}',
      _ => _first.jarName,
    };
  }
}
