// --- File: features\notebook\presentation\bloc\notebook_bloc.dart ---

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../pages/domain/entities/page.dart'; // Import Page
import '../../../pages/domain/repositories/page_repository.dart';
import 'notebook_event.dart';
import 'notebook_state.dart';

class NotebookBloc extends Bloc<NotebookEvent, NotebookState> {
  final PageRepository _pageRepository;

  NotebookBloc({required PageRepository pageRepository})
      : _pageRepository = pageRepository,
        super(const NotebookState()) {
    on<LoadHierarchy>(_onLoadHierarchy);
    on<CreatePage>(_onCreatePage);
    on<UpdatePageName>(_onUpdatePageName);
    on<DeletePage>(_onDeletePage);
    // --- REGISTER THE NEW EVENT HANDLER ---
    on<TogglePageExpansion>(_onTogglePageExpansion);
    on<SearchTopics>(_onSearchTopics);
  }


  void _onSearchTopics(SearchTopics event, Emitter<NotebookState> emit) {
    emit(state.copyWith(searchQuery: event.query));
  }

  // --- ADD THIS NEW HANDLER METHOD ---
  void _onTogglePageExpansion(
      TogglePageExpansion event, Emitter<NotebookState> emit) {
    // Create a mutable copy of the current set of expanded IDs.
    final newSet = Set<String>.from(state.expandedPageIds);
    if (newSet.contains(event.pageId)) {
      // If it's already there, remove it (collapse).
      newSet.remove(event.pageId);
    } else {
      // Otherwise, add it (expand).
      newSet.add(event.pageId);
    }
    // Emit a new state with the updated set.
    emit(state.copyWith(expandedPageIds: newSet));
  }

  // --- THIS HANDLER IS COMPLETELY REWRITTEN ---
  Future<void> _onLoadHierarchy(
      LoadHierarchy event, Emitter<NotebookState> emit) async {
    // ... existing _onLoadHierarchy logic remains unchanged ...
    emit(state.copyWith(status: NotebookStatus.loading));
    try {
      // 1. Fetch the flat list of all pages
      final allPages = await _pageRepository.getAllPages();

      // 2. Process the flat list into a hierarchical structure
      final List<Page> topLevelPages = [];
      final Map<String, List<Page>> childrenMap = {};

      for (final page in allPages) {
        if (page.parentPageId == null) {
          // It's a top-level page
          topLevelPages.add(page);
        } else {
          // It's a child page
          // If the map doesn't have an entry for this parent yet, create one
          if (!childrenMap.containsKey(page.parentPageId)) {
            childrenMap[page.parentPageId!] = [];
          }
          // Add the child page to its parent's list
          childrenMap[page.parentPageId!]!.add(page);
        }
      }

      // Optional: Sort pages alphabetically for a better UX
      topLevelPages.sort((a, b) => a.name.compareTo(b.name));
      childrenMap.forEach((_, children) {
        children.sort((a, b) => a.name.compareTo(b.name));
      });

      // 3. Emit the new, structured state
      emit(state.copyWith(
        status: NotebookStatus.success,
        topLevelPages: topLevelPages,
        childrenMap: childrenMap,
      ));
    } catch (e) {
      emit(state.copyWith(
          status: NotebookStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onCreatePage(
      CreatePage event, Emitter<NotebookState> emit) async {
    // ... existing _onCreatePage logic remains unchanged ...
    try {
      await _pageRepository.createPage(
          name: event.name, parentPageId: event.parentPageId);
      // After creating, refresh the entire hierarchy
      add(LoadHierarchy());
    } catch (e) {
      // Optionally, emit a specific error state for creation failure
    }
  }

  Future<void> _onUpdatePageName(
      UpdatePageName event, Emitter<NotebookState> emit) async {
    // ... existing _onUpdatePageName logic remains unchanged ...
    try {
      await _pageRepository.updatePageName(
          pageId: event.pageId, newName: event.newName);
      add(LoadHierarchy()); // Refresh the view
    } catch (e) {
      // Handle error
    }
  }

  Future<void> _onDeletePage(
      DeletePage event, Emitter<NotebookState> emit) async {
    // ... existing _onDeletePage logic remains unchanged ...
    try {
      await _pageRepository.deletePage(pageId: event.pageId);
      add(LoadHierarchy()); // Refresh the view
    } catch (e) {
      // Handle error
    }
  }
}
