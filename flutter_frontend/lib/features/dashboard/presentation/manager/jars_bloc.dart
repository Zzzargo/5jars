import 'package:five_jars_ultra/core/common/resource.dart';
import 'package:five_jars_ultra/core/config/injection_container.dart';
import 'package:five_jars_ultra/core/config/notification_service.dart';
import 'package:five_jars_ultra/features/dashboard/data/jars_client.dart';
import 'package:five_jars_ultra/features/dashboard/models/jar_model.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/jars_event.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/jars_state.dart';
import 'package:five_jars_ultra/features/transactions/presentation/manager/transactions_bloc.dart';
import 'package:five_jars_ultra/features/transactions/presentation/manager/transactions_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class JarsBloc extends Bloc<JarsEvent, JarsState> {
  final JarsClient _client;
  final NotificationService notificationService =
      serviceLocator<NotificationService>();

  JarsBloc(this._client) : super(JarsInitial()) {
    on<JarsFetchRequested>((event, emit) async {
      emit(JarsLoading());
      final result = await _client.getJars();

      switch (result) {
        case ResourceSuccess s:
          emit(JarsLoadSuccess(s.data));
        case ResourceError e:
          emit(JarsLoadFailure(e.message));
      }
    });

    on<NewJarRequested>((event, emit) async {
      final previousState = state;
      List<JarModel> currentJars = [];
      if (state is JarsLoadSuccess) {
        currentJars = (state as JarsLoadSuccess).jars;
      }

      emit(JarsLoading());

      final result = await _client.createJar(event.request);

      switch (result) {
        case ResourceSuccess s:
          final updatedJars = List<JarModel>.from(currentJars)..add(s.data);
          emit(JarsLoadSuccess(updatedJars));
        case ResourceError e:
          // Keep showing the jars, a rejected one is not a loading failure
          emit(previousState);
          notificationService.showError(e.message);
      }
    });

    on<JarEditRequested>((event, emit) async {
      final result = await _client.updateJar(event.jarId, event.request);

      switch (result) {
        case ResourceSuccess<JarModel> _:
          final currentState = state;
          if (currentState is JarsLoadSuccess) {
            // Create a new list with the updated jar replaced
            final updatedList = currentState.jars.map((j) {
              return j.id == result.data.id ? result.data : j;
            }).toList();

            emit(JarsLoadSuccess(updatedList));

            // The transactions show the name of their jar
            final TransactionsBloc transactionsBloc =
                serviceLocator<TransactionsBloc>();
            transactionsBloc.add(TransactionsFetchRequested());
          }
          break;

        case ResourceError<JarModel> e:
          notificationService.showError(e.message);
          break;
      }
    });

    on<JarDeleteRequested>((event, emit) async {
      final result = await _client.deleteJar(event.jarId);

      switch (result) {
        case ResourceSuccess<void> _:
          final currentState = state;
          if (currentState is JarsLoadSuccess) {
            final remainingJars = currentState.jars
                .where((j) => j.id != event.jarId)
                .toList();

            emit(JarsLoadSuccess(remainingJars));
          }
          notificationService.showSuccess('Jar deleted');
          break;

        case ResourceError<void> e:
          notificationService.showError(e.message);
          break;
      }
    });

    on<JarDepositRequested>((event, emit) async {
      final result = await _client.depositToJar(event.jarId, event.request);

      switch (result) {
        case ResourceSuccess<JarModel> _:
          final currentState = state;
          if (currentState is JarsLoadSuccess) {
            // Create a new list with the updated jar replaced
            final updatedList = currentState.jars.map((j) {
              return j.id == result.data.id ? result.data : j;
            }).toList();

            emit(JarsLoadSuccess(updatedList));

            // Trigger a refresh of the transactions list after a successful deposit
            final TransactionsBloc transactionsBloc =
                serviceLocator<TransactionsBloc>();
            transactionsBloc.add(TransactionsFetchRequested());
          }
          break;

        case ResourceError<JarModel> e:
          notificationService.showError(e.message);
          break;
      }
    });

    on<JarWithdrawRequested>((event, emit) async {
      final result = await _client.withdrawFromJar(event.jarId, event.request);

      switch (result) {
        case ResourceSuccess<JarModel> _:
          final currentState = state;
          if (currentState is JarsLoadSuccess) {
            // Create a new list with the updated jar replaced
            final updatedList = currentState.jars.map((j) {
              return j.id == result.data.id ? result.data : j;
            }).toList();

            emit(JarsLoadSuccess(updatedList));
            final TransactionsBloc transactionsBloc =
                serviceLocator<TransactionsBloc>();
            transactionsBloc.add(TransactionsFetchRequested());
          }
          break;

        case ResourceError<JarModel> e:
          notificationService.showError(e.message);
          break;
      }
    });

    on<JarTransferRequested>((event, emit) async {
      final result = await _client.transfer(event.fromJarId, event.request);

      switch (result) {
        case ResourceSuccess<List<JarModel>> _:
          final currentState = state;
          if (currentState is JarsLoadSuccess) {
            // Create a new list with both updated jars replaced
            final updatedJars = {for (final j in result.data) j.id: j};
            final updatedList = currentState.jars
                .map((j) => updatedJars[j.id] ?? j)
                .toList();

            emit(JarsLoadSuccess(updatedList));
            final TransactionsBloc transactionsBloc =
                serviceLocator<TransactionsBloc>();
            transactionsBloc.add(TransactionsFetchRequested());
          }
          break;

        case ResourceError<List<JarModel>> e:
          notificationService.showError(e.message);
          break;
      }
    });

    on<DistributeIncomeRequested>((event, emit) async {
      final result = await _client.distributeIncome(event.request);

      switch (result) {
        case ResourceSuccess<List<JarModel>> s:
          emit(JarsLoadSuccess(s.data));
          notificationService.showSuccess('Income distributed successfully');
          final TransactionsBloc transactionsBloc =
              serviceLocator<TransactionsBloc>();
          transactionsBloc.add(TransactionsFetchRequested());
          break;

        case ResourceError<List<JarModel>> e:
          notificationService.showError(e.message);
      }
    });

    on<JarsResetRequested>((event, emit) {
      emit(JarsInitial());
    });
  }

  void reset() {
    add(JarsResetRequested());
  }
}
