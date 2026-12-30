import 'package:decimal/decimal.dart';

class TransferRequest {
  final String toJarId;
  final Decimal amount;
  final String description;

  TransferRequest({
    required this.toJarId,
    required this.amount,
    required this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'to_jar_id': toJarId,
      'amount': amount.toString(),
      'description': description,
    };
  }
}
