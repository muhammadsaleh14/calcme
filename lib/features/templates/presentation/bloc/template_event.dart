import 'package:equatable/equatable.dart';

abstract class TemplatesEvent extends Equatable {
  const TemplatesEvent();
  @override
  List<Object?> get props => [];
}

/// Dispatched to load all of the user's templates.
class LoadTemplates extends TemplatesEvent {}

/// Dispatched to create a new template.
class CreateTemplate extends TemplatesEvent {
  final String name;
  final String expression;
  final String? label;

  const CreateTemplate({
    required this.name,
    required this.expression,
    this.label,
  });

  @override
  List<Object?> get props => [name, expression, label];
}

/// Dispatched to delete an existing template.
class DeleteTemplate extends TemplatesEvent {
  final String templateId;

  const DeleteTemplate({required this.templateId});

  @override
  List<Object?> get props => [templateId];
}