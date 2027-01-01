import 'package:five_jars_ultra/features/transactions/models/transaction_group.dart';
import 'package:five_jars_ultra/features/transactions/models/transaction_model.dart';
import 'package:five_jars_ultra/features/transactions/models/transactions_filters.dart';

sealed class TransactionsState {}

class TransactionsInitial extends TransactionsState {}

class TransactionsLoading extends TransactionsState {
  final TransactionsFilters filters;
  // Don't lose the filters between state changes
  TransactionsLoading(this.filters);
}

class TransactionsLoadSuccess extends TransactionsState {
  final List<TransactionModel> transactions;
  final TransactionsFilters filters;
  final int currentPage;
  final bool hasReachedMax;
  final bool isFetchingMore; // To show a little spinner while loading

  TransactionsLoadSuccess({
    required this.transactions,
    required this.filters,
    required this.currentPage,
    required this.hasReachedMax,
    this.isFetchingMore = false,
  });

  /// The operations they belong to. The last one is left out while there are
  /// more pages, because the rest of its transactions may be on the next one
  late final List<TransactionGroup> groups = () {
    final all = TransactionGroup.from(transactions);
    return hasReachedMax || all.isEmpty ? all : all.sublist(0, all.length - 1);
  }();

  // Helper for immutability
  TransactionsLoadSuccess copyWith({
    List<TransactionModel>? transactions,
    TransactionsFilters? filters,
    int? currentPage,
    bool? hasReachedMax,
    bool? isFetchingMore,
  }) {
    return TransactionsLoadSuccess(
      transactions: transactions ?? this.transactions,
      filters: filters ?? this.filters,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isFetchingMore: isFetchingMore ?? this.isFetchingMore,
    );
  }
}

class TransactionsLoadFailure extends TransactionsState {
  final String message;
  TransactionsLoadFailure(this.message);
}
