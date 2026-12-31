import 'package:five_jars_ultra/features/dashboard/dtos/jar_request.dart';
import 'package:five_jars_ultra/features/dashboard/dtos/money_op_request.dart';
import 'package:five_jars_ultra/features/dashboard/dtos/transfer_request.dart';

sealed class JarsEvent {}

class JarsFetchRequested extends JarsEvent {}

class JarsResetRequested extends JarsEvent {}

class NewJarRequested extends JarsEvent {
  final JarRequest request;

  NewJarRequested(this.request);
}

class JarEditRequested extends JarsEvent {
  final JarRequest request;
  final String jarId;

  JarEditRequested(this.jarId, this.request);
}

class JarDeleteRequested extends JarsEvent {
  final String jarId;

  JarDeleteRequested(this.jarId);
}

class JarDepositRequested extends JarsEvent {
  final MoneyOpRequest request;
  final String jarId;

  JarDepositRequested(this.jarId, this.request);
}

class JarWithdrawRequested extends JarsEvent {
  final MoneyOpRequest request;
  final String jarId;

  JarWithdrawRequested(this.jarId, this.request);
}

class JarTransferRequested extends JarsEvent {
  final TransferRequest request;
  final String fromJarId;

  JarTransferRequested(this.fromJarId, this.request);
}

class DistributeIncomeRequested extends JarsEvent {
  final MoneyOpRequest request;

  DistributeIncomeRequested(this.request);
}
