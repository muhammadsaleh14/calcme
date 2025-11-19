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
  final String searchQuery;

  const NotebookState({
    this.status = NotebookStatus.initial,
    this.topLevelPages = const [],
    this.childrenMap = const {},
    this.errorMessage,
    // --- INITIALIZE THE NEW PROPERTY ---
    this.expandedPageIds = const {},
    this.searchQuery = '',
  });
  // --- Filtering logic ---
  List<Page> get filteredTopLevelPages {
    if (searchQuery.trim().isEmpty) {
      return topLevelPages;
    }
    final allVisibleIds = _getAllVisibleIds();
    return topLevelPages
        .where((page) => allVisibleIds.contains(page.id))
        .toList();
  }

  /// Returns a filtered map of child pages based on the search query.
  Map<String, List<Page>> get filteredChildrenMap {
    if (searchQuery.trim().isEmpty) {
      return childrenMap;
    }
    final allVisibleIds = _getAllVisibleIds();
    final newMap = <String, List<Page>>{};

    // Rebuild the map, only including children that should be visible.
    childrenMap.forEach((parentId, children) {
      final visibleChildren =
          children.where((child) => allVisibleIds.contains(child.id)).toList();
      if (visibleChildren.isNotEmpty) {
        newMap[parentId] = visibleChildren;
      }
    });
    return newMap;
  }

  /// Private helper to compute the set of all page IDs that should be visible.
  /// A page is visible if it matches the search query OR is an ancestor of a matching page.
  Set<String> _getAllVisibleIds() {
    final query = searchQuery.toLowerCase();
    final visibleIds = <String>{};
    if (query.isEmpty) return visibleIds;

    // For efficient parent lookups
    final allPages = [...topLevelPages];
    childrenMap.values.forEach(allPages.addAll);
    final pageById = {for (var page in allPages) page.id: page};

    for (final page in allPages) {
      if (page.name.toLowerCase().contains(query)) {
        // Add the matching page itself
        visibleIds.add(page.id);
        // Add all of its parents up to the root
        var parent = pageById[page.parentPageId];
        while (parent != null) {
          visibleIds.add(parent.id);
          parent = pageById[parent.parentPageId];
        }
      }
    }
    return visibleIds;
  }

  NotebookState copyWith({
    NotebookStatus? status,
    String? searchQuery,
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
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  // --- UPDATE PROPS ---
  List<Object?> get props => [
        status,
        topLevelPages,
        childrenMap,
        errorMessage,
        expandedPageIds,
        searchQuery,
      ];
}
