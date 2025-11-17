import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class TransactionObject extends Equatable {
  final String id;
  final String expression;
  final String? label;
  final double result;
  final String? assignedVariable;
  final Timestamp createdAt;
  final Map<String, double> contextSnapshot;
  final Map<String, String> operandLabels;

  const TransactionObject({
    required this.id,
    required this.expression,
    this.label,
    required this.result,
    this.assignedVariable,
    required this.createdAt,
    required this.contextSnapshot,
    required this.operandLabels,
  });

  @override
  List<Object?> get props => [
        id,
        expression,
        label,
        result,
        assignedVariable,
        createdAt,
        contextSnapshot,
        operandLabels,
      ];
}
