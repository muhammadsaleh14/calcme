import 'package:equatable/equatable.dart';
import 'package:calcme/features/templates/domain/entities/template.dart';

enum TemplatesStatus { initial, loading, success, failure }

class TemplatesState extends Equatable {
  final TemplatesStatus status;
  final List<Template> templates;
  final String? errorMessage;

  const TemplatesState({
    this.status = TemplatesStatus.initial,
    this.templates = const [],
    this.errorMessage,
  });

  TemplatesState copyWith({
    TemplatesStatus? status,
    List<Template>? templates,
    String? errorMessage,
  }) {
    return TemplatesState(
      status: status ?? this.status,
      templates: templates ?? this.templates,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, templates, errorMessage];
}