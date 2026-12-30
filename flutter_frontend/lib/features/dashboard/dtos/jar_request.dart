import 'package:decimal/decimal.dart';

/// The fields of a jar that the user can choose, both when creating and when
/// editing it
class JarRequest {
  String name;
  String description;
  Decimal coefficient;

  JarRequest({
    required this.coefficient,
    required this.description,
    required this.name,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'coefficient': coefficient.toString(),
    };
  }
}
