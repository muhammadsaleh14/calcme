import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class Template extends Equatable {
  final String id;
  final String name;
  final String expression;
  final String? label;
  final Timestamp createdAt;

  const Template({
    required this.id,
    required this.name,
    required this.expression,
    this.label,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, name, expression, label, createdAt];
}