// --- File: features\pages\data\models\transaction_object_model.dart ---

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/transaction_object.dart';

class TransactionObjectModel extends TransactionObject {
  const TransactionObjectModel({
    required super.id,
     super.pageId,
    required super.expression,
    super.label,
    required super.result,
    super.assignedVariable,
    required super.createdAt,
    required super.contextSnapshot,
    required super.operandLabels,
  });

  factory TransactionObjectModel.fromSnapshot(DocumentSnapshot doc,
      {String? parentPageId}) {
    final data = doc.data() as Map<String, dynamic>;
    return TransactionObjectModel(
      id: doc.id,
      pageId: parentPageId ?? doc.reference.parent.parent?.id,
      expression: data['expression'] ?? '',
      label: data['label'],
      result: (data['result'] as num?)?.toDouble() ?? 0.0,
      assignedVariable: data['assignedVariable'],
      createdAt: data['createdAt'] ?? Timestamp.now(),
      contextSnapshot: Map<String, double>.from(data['contextSnapshot'] ?? {}),
      operandLabels: Map<String, String>.from(data['operandLabels'] ?? {}),
    );
  }

  // MODIFIED AND ENHANCED toMap METHOD
  // This converts an entity instance into a map for saving to Firebase.
  // It's static so it can be called without an instance of TransactionObjectModel.
  static Map<String, dynamic> toMap(TransactionObject transaction) {
    return {
      'expression': transaction.expression,
      'label': transaction.label,
      'result': transaction.result,
      'assignedVariable': transaction.assignedVariable,
      'createdAt': transaction.createdAt, // Keep original creation time
      'contextSnapshot': transaction.contextSnapshot,
      'operandLabels': transaction.operandLabels,
    };
  }
}
