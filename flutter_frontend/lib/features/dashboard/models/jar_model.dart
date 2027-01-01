import 'package:decimal/decimal.dart';
import 'package:five_jars_ultra/features/dashboard/models/jar_color.dart';

class JarModel {
  final String id;
  final String name;
  final String? description;
  final Decimal balance;
  final Decimal coefficient;
  final JarColor color;
  final DateTime createdAt;

  JarModel({
    required this.id,
    required this.name,
    this.description,
    required this.balance,
    required this.coefficient,
    required this.color,
    required this.createdAt,
  });

  factory JarModel.fromJson(Map<String, dynamic> json) {
    return JarModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      balance: Decimal.parse(json['balance'].toString()),
      coefficient: Decimal.parse(json['coefficient'].toString()),
      color: JarColor.fromApi(json['color']),
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
