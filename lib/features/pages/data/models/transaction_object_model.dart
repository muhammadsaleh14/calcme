import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/transaction_object.dart';

class TransactionObjectModel extends TransactionObject {
  const TransactionObjectModel({
    required super.id,
    required super.expression,
    super.label,
    required super.result,
    super.assignedVariable,
    required super.createdAt,
    required super.contextSnapshot,
    required super.operandLabels,
  });

  factory TransactionObjectModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TransactionObjectModel(
      id: doc.id,
      expression: data['expression'] ?? '',
      label: data['label'],
      result: (data['result'] as num?)?.toDouble() ?? 0.0,
      assignedVariable: data['assignedVariable'],
      createdAt: data['createdAt'] ?? Timestamp.now(),
      contextSnapshot: Map<String, double>.from(data['contextSnapshot'] ?? {}),
      operandLabels: Map<String, String>.from(data['operandLabels'] ?? {}),
    );
  }

  // We also need a way to convert our entity TO a map for saving to Firebase
  static Map<String, dynamic> toMap(TransactionObject transaction) {
    return {
      'expression': transaction.expression,
      'label': transaction.label,
      'result': transaction.result,
      'assignedVariable': transaction.assignedVariable,
      'createdAt': transaction.createdAt,
      'contextSnapshot': transaction.contextSnapshot,
      'operandLabels': transaction.operandLabels,
    };
  }
}