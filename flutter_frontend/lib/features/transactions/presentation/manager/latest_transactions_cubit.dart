import 'dart:async';

import 'package:five_jars_ultra/core/common/resource.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/jars_bloc.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/jars_state.dart';
import 'package:five_jars_ultra/features/transactions/data/transactions_client.dart';
import 'package:five_jars_ultra/features/transactions/models/transaction_group.dart';
import 'package:five_jars_ultra/features/transactions/presentation/manager/latest_transactions_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The latest operations, for the dashboard. Separate from TransactionsBloc,
/// whose list depends on the filters of the transactions screen.
///
/// It follows the jars: any operation with money changes them too
class LatestTransactionsCubit extends Cubit<LatestTransactionsState> {
  static const int _count = 5;
  static const int _pageSize = 50;

  final TransactionsClient _client;
  late final StreamSubscription<JarsState> _jarsSubscription;

  // Tells whether a newer request was made while waiting for a response
  int _lastRequest = 0;

  LatestTransactionsCubit(this._client, JarsBloc jarsBloc)
    : super(LatestTransactionsLoading()) {
    _jarsSubscription = jarsBloc.stream.listen(_onJarsChanged);
    _onJarsChanged(jarsBloc.state);
  }

  void _onJarsChanged(JarsState jarsState) {
    switch (jarsState) {
      case JarsLoadSuccess():
        _load();
      case JarsLoadFailure(:final message):
        emit(LatestTransactionsLoadFailure(message));
      case JarsInitial() || JarsLoading():
        break;
    }
  }

  Future<void> _load() async {
    final request = ++_lastRequest;

    // An income has a transaction for each jar, so the number needed for
    // [_count] operations isn't known. Ask for more until there are enough
    for (int size = _pageSize; ; size *= 4) {
      final result = await _client.getAllTransactions(pageSize: size);
      if (isClosed || request != _lastRequest) return;

      switch (result) {
        case ResourceSuccess(:final data):
          final groups = TransactionGroup.from(data);

          // The last group may be cut off by the end of the page, so one more
          // is needed, unless there are no other transactions
          if (groups.length <= _count && data.length >= size) continue;

          emit(LatestTransactionsLoadSuccess(groups.take(_count).toList()));
        case ResourceError(:final message):
          emit(LatestTransactionsLoadFailure(message));
      }
      return;
    }
  }

  @override
  Future<void> close() {
    _jarsSubscription.cancel();
    return super.close();
  }
}
