// --- File: features\notebook\presentation\bloc\notebook_state.dart ---

import 'package:equatable/equatable.dart';
import '../../../pages/domain/entities/page.dart';

enum NotebookStatus { initial, loading, success, failure }

class NotebookState extends Equatable {
  final NotebookStatus status;
  final List<Page> topLevelPages;
  final Map<String, List<Page>> childrenMap;
  final String? errorMessage;
  // --- ADD THIS PROPERTY ---
  final Set<String> expandedPageIds;

  const NotebookState({
    this.status = NotebookStatus.initial,
    this.topLevelPages = const [],
    this.childrenMap = const {},
    this.errorMessage,
    // --- INITIALIZE THE NEW PROPERTY ---
    this.expandedPageIds = const {},
  });

  NotebookState copyWith({
    NotebookStatus? status,
    List<Page>? topLevelPages,
    Map<String, List<Page>>? childrenMap,
    String? errorMessage,
    // --- ADD TO COPYWITH ---
    Set<String>? expandedPageIds,
  }) {
    return NotebookState(
      status: status ?? this.status,
      topLevelPages: topLevelPages ?? this.topLevelPages,
      childrenMap: childrenMap ?? this.childrenMap,
      errorMessage: errorMessage ?? this.errorMessage,
      // --- ASSIGN IN COPYWITH ---
      expandedPageIds: expandedPageIds ?? this.expandedPageIds,
    );
  }

  @override
  // --- UPDATE PROPS ---
  List<Object?> get props =>
      [status, topLevelPages, childrenMap, errorMessage, expandedPageIds];
}
