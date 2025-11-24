import 'package:calcme/features/templates/domain/entities/template.dart';

abstract class TemplateRepository {
  /// Fetches all templates for the current user.
  Future<List<Template>> getAllTemplates();

  /// Creates a new template for the current user.
  Future<void> createTemplate({
    required String name,
    required String expression,
    String? label,
  });

  /// Deletes a specific template by its ID.
  Future<void> deleteTemplate({required String templateId});
}