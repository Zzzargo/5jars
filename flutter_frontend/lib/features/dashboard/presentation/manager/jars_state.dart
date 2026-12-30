import 'package:five_jars_ultra/features/dashboard/models/jar_model.dart';

sealed class JarsState {}

class JarsInitial extends JarsState {}

class JarsLoading extends JarsState {}

class JarsLoadSuccess extends JarsState {
  /// Sorted by coefficient, the biggest first
  final List<JarModel> jars;

  // Sorting here covers every change to the jars, not only the first load
  JarsLoadSuccess(List<JarModel> jars) : jars = [...jars]..sort(_compareJars);

  static int _compareJars(JarModel a, JarModel b) {
    final byCoefficient = b.coefficient.compareTo(a.coefficient);
    if (byCoefficient != 0) return byCoefficient;

    // Equal coefficients: the oldest first. The ID keeps the order fixed for
    // jars created at the same time
    final byAge = a.createdAt.compareTo(b.createdAt);
    return byAge != 0 ? byAge : a.id.compareTo(b.id);
  }
}

class JarsLoadFailure extends JarsState {
  final String message;
  JarsLoadFailure(this.message);
}
