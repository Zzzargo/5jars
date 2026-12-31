import 'dart:math';

import 'package:decimal/decimal.dart';
import 'package:five_jars_ultra/features/dashboard/models/jar_model.dart';

/// The jar with the biggest coefficient isn't filled to the brim
const double _fullest = 0.85;

/// Enough for the smallest coefficients to be visible
const double _emptiest = 0.08;

/// Tells how full to draw each jar, from 0 to 1, by jar ID. It shows the
/// coefficients compared with the biggest one: they add up to 100%, so jars
/// filled by the coefficient itself would nearly always look empty
Map<String, double> jarFullness(List<JarModel> jars) {
  final biggest = jars.fold(
    Decimal.zero,
    (biggest, jar) => jar.coefficient > biggest ? jar.coefficient : biggest,
  );

  return {
    for (final jar in jars)
      jar.id: jar.coefficient <= Decimal.zero
          ? 0
          : max(_emptiest, (jar.coefficient / biggest).toDouble() * _fullest),
  };
}
