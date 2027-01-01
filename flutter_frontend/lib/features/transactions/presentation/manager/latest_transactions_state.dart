import 'package:five_jars_ultra/features/transactions/models/transaction_group.dart';

sealed class LatestTransactionsState {}

class LatestTransactionsLoading extends LatestTransactionsState {}

class LatestTransactionsLoadSuccess extends LatestTransactionsState {
  final List<TransactionGroup> groups;
  LatestTransactionsLoadSuccess(this.groups);
}

class LatestTransactionsLoadFailure extends LatestTransactionsState {
  final String message;
  LatestTransactionsLoadFailure(this.message);
}
