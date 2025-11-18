import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class TransactionObject extends Equatable {
  final String id;
  final String? pageId;
  final String expression;
  final String? label;
  final double result;
  final String? assignedVariable;
  final Timestamp createdAt;
  final Map<String, double> contextSnapshot;
  final Map<String, String> operandLabels;
  

  const TransactionObject({
    required this.id,
    this.pageId, 
    required this.expression,
    this.label,
    required this.result,
    this.assignedVariable,
    required this.createdAt,
    required this.contextSnapshot,
    required this.operandLabels,
  });

  TransactionObject copyWith({
    String? id,
    String? pageId, 
    String? expression,
    String? label,
    double? result,
    String? assignedVariable,
    Timestamp? createdAt,
    Map<String, double>? contextSnapshot,
    Map<String, String>? operandLabels,
  }) {
    return TransactionObject(
      id: id ?? this.id,
      pageId: pageId ?? this.pageId, 
      expression: expression ?? this.expression,
      label: label ?? this.label,
      result: result ?? this.result,
      assignedVariable: assignedVariable ?? this.assignedVariable,
      createdAt: createdAt ?? this.createdAt,
      contextSnapshot: contextSnapshot ?? this.contextSnapshot,
      operandLabels: operandLabels ?? this.operandLabels,
    );
  }

  @override
  List<Object?> get props => [
        id,
        pageId,
        expression,
        label,
        result,
        assignedVariable,
        createdAt,
        contextSnapshot,
        operandLabels,
      ];
}
