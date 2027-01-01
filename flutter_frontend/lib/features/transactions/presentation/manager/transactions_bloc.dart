import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:five_jars_ultra/core/common/resource.dart';
import 'package:five_jars_ultra/core/config/injection_container.dart';
import 'package:five_jars_ultra/core/config/notification_service.dart';
import 'package:five_jars_ultra/features/transactions/data/transactions_client.dart';
import 'package:five_jars_ultra/features/transactions/models/transaction_model.dart';
import 'package:five_jars_ultra/features/transactions/models/transactions_filters.dart';
import 'package:five_jars_ultra/features/transactions/presentation/manager/transactions_event.dart';
import 'package:five_jars_ultra/features/transactions/presentation/manager/transactions_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/transformers.dart';

class TransactionsBloc extends Bloc<TransactionsEvent, TransactionsState> {
  final TransactionsClient _client;
  static const int _pageSize = 100;

  /// How many operations to add at once. They must be enough to fill the screen,
  /// because more are loaded only by scrolling
  static const int _groupsPerLoad = 40;
  static const _fetchMoreDebounceDuration = Duration(milliseconds: 300);

  // Tells whether the list was loaded again or reset while waiting for a response
  int _lastRequest = 0;

  TransactionsBloc(this._client) : super(TransactionsInitial()) {
    // First fetch
    on<TransactionsFetchRequested>((event, emit) {
      final TransactionsFilters filters = switch (state) {
        TransactionsLoadSuccess(:final filters) => filters,
        TransactionsLoading(:final filters) => filters,
        _ => const TransactionsFilters(),
      };
      return _onLoad(filters, emit);
    });

    on<TransactionsFilterChanged>(
      (event, emit) => _onLoad(event.filters, emit),
    );

    // `Load more` fetches
    on<MoreTransactionsRequested>(
      _onLoadMore,
      transformer: (events, mapper) {
        return droppable<MoreTransactionsRequested>().call(
          events.throttleTime(_fetchMoreDebounceDuration),
          mapper,
        );
      },
    );

    on<TransactionsResetRequested>((event, emit) {
      _lastRequest++;
      emit(TransactionsInitial());
    });
  }

  Future<void> _onLoad(
    TransactionsFilters filters,
    Emitter<TransactionsState> emit,
  ) async {
    final request = ++_lastRequest;

    // Keep the filters in the loading state to avoid losing them
    emit(TransactionsLoading(filters));

    final result = await _fetch(filters);
    if (request == _lastRequest) emit(result);
  }

  Future<void> _onLoadMore(
    MoreTransactionsRequested event,
    Emitter<TransactionsState> emit,
  ) async {
    final currentState = state;
    if (currentState is! TransactionsLoadSuccess ||
        currentState.hasReachedMax ||
        currentState.isFetchingMore) {
      return;
    }
    final request = _lastRequest;

    // Tell the UI we are fetching more
    emit(currentState.copyWith(isFetchingMore: true));

    final result = await _fetch(currentState.filters, previous: currentState);
    if (request != _lastRequest) return;

    if (result is TransactionsLoadFailure) {
      emit(currentState.copyWith(isFetchingMore: false));
      serviceLocator<NotificationService>().showError(
        'Could not load more transactions',
      );
    } else {
      emit(result);
    }
  }

  /// Adds pages to the [previous] ones until there are enough new operations. An
  /// income has a transaction for each jar, so their number isn't known before
  Future<TransactionsState> _fetch(
    TransactionsFilters filters, {
    TransactionsLoadSuccess? previous,
  }) async {
    final wantedGroups = (previous?.groups.length ?? 0) + _groupsPerLoad;

    // By ID, because new transactions push older ones to the next page, which
    // would repeat them
    final transactions = {
      for (final t in previous?.transactions ?? <TransactionModel>[]) t.id: t,
    };

    for (int page = (previous?.currentPage ?? -1) + 1; ; page++) {
      final result = await _client.getAllTransactions(
        page: page,
        pageSize: _pageSize,
        filters: filters,
      );

      switch (result) {
        case ResourceSuccess(:final data):
          for (final t in data) {
            transactions.putIfAbsent(t.id, () => t);
          }

          final loaded = TransactionsLoadSuccess(
            transactions: transactions.values.toList(),
            filters: filters,
            currentPage: page,
            hasReachedMax: data.length < _pageSize,
          );
          if (loaded.hasReachedMax || loaded.groups.length >= wantedGroups) {
            return loaded;
          }
        case ResourceError(:final message):
          return TransactionsLoadFailure(message);
      }
    }
  }

  void reset() {
    add(TransactionsResetRequested());
  }
}
