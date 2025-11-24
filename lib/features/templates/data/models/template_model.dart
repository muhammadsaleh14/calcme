import 'package:calcme/features/templates/domain/entities/template.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TemplateModel extends Template {
  const TemplateModel({
    required super.id,
    required super.name,
    required super.expression,
    super.label,
    required super.createdAt,
  });

  factory TemplateModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TemplateModel(
      id: doc.id,
      name: data['name'] ?? '',
      expression: data['expression'] ?? '',
      label: data['label'],
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  static Map<String, dynamic> toMap(Template template) {
    return {
      'name': template.name,
      'expression': template.expression,
      'label': template.label,
      'createdAt': template.createdAt,
    };
  }
}