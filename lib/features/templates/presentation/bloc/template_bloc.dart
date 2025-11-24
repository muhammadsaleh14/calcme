import 'package:calcme/features/templates/domain/repositories/template_repository.dart';
import 'package:calcme/features/templates/presentation/bloc/template_event.dart';
import 'package:calcme/features/templates/presentation/bloc/template_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TemplatesBloc extends Bloc<TemplatesEvent, TemplatesState> {
  final TemplateRepository _templateRepository;

  TemplatesBloc({required TemplateRepository templateRepository})
      : _templateRepository = templateRepository,
        super(const TemplatesState()) {
    on<LoadTemplates>(_onLoadTemplates);
    on<CreateTemplate>(_onCreateTemplate);
    on<DeleteTemplate>(_onDeleteTemplate);
  }

  Future<void> _onLoadTemplates(
      LoadTemplates event, Emitter<TemplatesState> emit) async {
    emit(state.copyWith(status: TemplatesStatus.loading));
    try {
      final templates = await _templateRepository.getAllTemplates();
      emit(state.copyWith(
          status: TemplatesStatus.success, templates: templates));
    } catch (e) {
      emit(state.copyWith(
          status: TemplatesStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onCreateTemplate(
      CreateTemplate event, Emitter<TemplatesState> emit) async {
    try {
      await _templateRepository.createTemplate(
        name: event.name,
        expression: event.expression,
        label: event.label,
      );
      // After creating, refresh the list of templates.
      add(LoadTemplates());
    } catch (e) {
      // Optionally, emit a specific error state.
    }
  }

  Future<void> _onDeleteTemplate(
      DeleteTemplate event, Emitter<TemplatesState> emit) async {
    try {
      await _templateRepository.deleteTemplate(templateId: event.templateId);
      // After deleting, refresh the list.
      add(LoadTemplates());
    } catch (e) {
      // Optionally, emit a specific error state.
    }
  }
}