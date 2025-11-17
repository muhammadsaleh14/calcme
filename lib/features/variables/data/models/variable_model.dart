import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/variable.dart';

class VariableModel extends Variable {
  const VariableModel({
    required super.id,
    required super.name,
    required super.currentValue,
  });

  factory VariableModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VariableModel(
      id: doc.id,
      name: data['name'] ?? '',
      // Ensure currentValue is treated as double
      currentValue: (data['currentValue'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
