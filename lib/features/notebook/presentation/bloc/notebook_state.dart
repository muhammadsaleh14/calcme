// --- File: features\notebook\presentation\bloc\notebook_state.dart ---

import 'package:equatable/equatable.dart';
import '../../../pages/domain/entities/page.dart';

enum NotebookStatus { initial, loading, success, failure }

class NotebookState extends Equatable {
  final NotebookStatus status;
  // REMOVE THE OLD LIST
  // final List<Page> pages;

  // ADD THESE NEW PROPERTIES
  final List<Page> topLevelPages;
  final Map<String, List<Page>> childrenMap;
  final String? errorMessage;

  const NotebookState({
    this.status = NotebookStatus.initial,
    // REMOVE THIS
    // this.pages = const [],

    // INITIALIZE NEW PROPERTIES
    this.topLevelPages = const [],
    this.childrenMap = const {},
    this.errorMessage,
  });

  NotebookState copyWith({
    NotebookStatus? status,
    // REMOVE THIS
    // List<Page>? pages,

    // ADD THESE
    List<Page>? topLevelPages,
    Map<String, List<Page>>? childrenMap,
    String? errorMessage,
  }) {
    return NotebookState(
      status: status ?? this.status,
      // REMOVE THIS
      // pages: pages ?? this.pages,

      // ADD THESE
      topLevelPages: topLevelPages ?? this.topLevelPages,
      childrenMap: childrenMap ?? this.childrenMap,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  // UPDATE PROPS
  List<Object?> get props => [status, topLevelPages, childrenMap, errorMessage];
}
