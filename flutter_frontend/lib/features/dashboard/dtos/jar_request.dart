import 'package:decimal/decimal.dart';
import 'package:five_jars_ultra/features/dashboard/models/jar_color.dart';

/// The fields of a jar that the user can choose, both when creating and when
/// editing it
class JarRequest {
  String name;
  String description;
  Decimal coefficient;
  JarColor color;

  JarRequest({
    required this.coefficient,
    required this.color,
    required this.description,
    required this.name,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'coefficient': coefficient.toString(),
      'color': color.apiValue,
    };
  }
}
