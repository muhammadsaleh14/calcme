// In lib/features/notebook/presentation/bloc/notebook_event.dart
import 'package:equatable/equatable.dart';

abstract class NotebookEvent extends Equatable {
  const NotebookEvent();
  @override
  List<Object?> get props => [];
}

class LoadHierarchy extends NotebookEvent {}

class CreatePage extends NotebookEvent {
  final String name;
  final String? parentPageId;

  const CreatePage({required this.name, this.parentPageId});
}

class UpdatePageName extends NotebookEvent {
  final String pageId;
  final String newName;

  const UpdatePageName({required this.pageId, required this.newName});
}

class DeletePage extends NotebookEvent {
  final String pageId;

  const DeletePage({required this.pageId});
}

class TogglePageExpansion extends NotebookEvent {
  final String pageId;

  const TogglePageExpansion(this.pageId);

  @override
  List<Object?> get props => [pageId];
}

class SearchTopics extends NotebookEvent {
  final String query;

  const SearchTopics(this.query);

  @override
  List<Object?> get props => [query];
}
