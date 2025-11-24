// --- File: features\pages\presentation\pages\ledger_page.dart ---

import 'package:calcme/app/di/injector.dart';
import 'package:calcme/features/common/widgets/custom_keyboard.dart';
import 'package:calcme/features/common/widgets/custom_keyboard_controller.dart';
import 'package:calcme/features/notebook/presentation/widgets/recursive_page_tile.dart';
import 'package:calcme/features/pages/domain/entities/page.dart';
import 'package:calcme/features/pages/presentation/widgets/autocomplete_suggestion_list.dart';
import 'package:calcme/features/pages/presentation/widgets/breadcrumb_bar.dart';
import 'package:calcme/features/pages/presentation/widgets/new_transaction_input_card.dart';
import 'package:calcme/features/pages/presentation/widgets/transaction_card.dart';
import 'package:calcme/features/templates/domain/entities/template.dart';
import 'package:calcme/features/templates/presentation/pages/template_browser_page.dart';
import 'package:flutter/material.dart' hide Page;
import 'package:flutter/services.dart'; // Required for SystemChannels
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/ledger_page_bloc.dart';
import '../bloc/ledger_page_event.dart';
import '../bloc/ledger_page_state.dart';

class LedgerPage extends StatefulWidget {
  final String pageId;

  const LedgerPage({super.key, required this.pageId});

  @override
  State<LedgerPage> createState() => _LedgerPageState();
}

class _LedgerPageState extends State<LedgerPage> {
  late final LedgerPageBloc _bloc;
  final _labelController = TextEditingController();
  final _labelFocusNode = FocusNode();
  final _expressionController = TextEditingController();
  final _expressionFocusNode = FocusNode();
  final _scrollController = ScrollController();
  final _keyboardController = CustomKeyboardController();

  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    _bloc = sl<LedgerPageBloc>()..add(LoadPage(widget.pageId));

    _labelFocusNode.addListener(_onFocusChange);
    _expressionFocusNode.addListener(_onFocusChange);

    _bloc.stream.listen((state) {
      if (_expressionController.text != state.currentExpression) {
        _expressionController.text = state.currentExpression;
        // Move cursor to the end when the state is cleared or updated externally
        _expressionController.selection = TextSelection.fromPosition(
          TextPosition(offset: _expressionController.text.length),
        );
      }
      if (_labelController.text != state.currentLabel) {
        _labelController.text = state.currentLabel;
        _labelController.selection = TextSelection.fromPosition(
          TextPosition(offset: _labelController.text.length),
        );
      }
    });
  }

  void _onFocusChange() {
    final hasFocus = _labelFocusNode.hasFocus || _expressionFocusNode.hasFocus;

    // This is the key to preventing the system keyboard.
    if (hasFocus) {
      SystemChannels.textInput.invokeMethod('TextInput.hide');
    }

    // Use the controller to set the correct custom keyboard view
    if (_labelFocusNode.hasFocus) {
      _keyboardController.showAlphabeticalView();
    } else if (_expressionFocusNode.hasFocus) {
      _keyboardController.showNumericView();
    }

    if (hasFocus != _isKeyboardVisible) {
      setState(() {
        _isKeyboardVisible = hasFocus;
        if (_isKeyboardVisible) {
          // Scroll to the bottom when the keyboard appears
          Future.delayed(const Duration(milliseconds: 300), () {
            if (_scrollController.hasClients) {
              _scrollController.animateTo(
                _scrollController.position.maxScrollExtent,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
              );
            }
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _labelFocusNode.removeListener(_onFocusChange);
    _expressionFocusNode.removeListener(_onFocusChange);
    _labelController.dispose();
    _labelFocusNode.dispose();
    _expressionController.dispose();
    _expressionFocusNode.dispose();
    _scrollController.dispose();
    _bloc.close();
    super.dispose();
  }

  void _onCharacterAppend(String char) {
    final activeController = _expressionFocusNode.hasFocus
        ? _expressionController
        : _labelController;

    final text = activeController.text;
    final selection = activeController.selection;
    final newText = text.replaceRange(selection.start, selection.end, char);
    activeController.text = newText;
    activeController.selection = TextSelection.fromPosition(
      TextPosition(offset: selection.start + char.length),
    );

    // Notify the BLoC of the change
    if (_expressionFocusNode.hasFocus) {
      _bloc.add(ExpressionChanged(activeController.text));
    } else {
      _bloc.add(LabelChanged(activeController.text));
    }
  }

  void _onDelete() {
    final activeController = _expressionFocusNode.hasFocus
        ? _expressionController
        : _labelController;

    final text = activeController.text;
    final selection = activeController.selection;
    if (selection.start == 0 && selection.end == 0) return;

    final newPosition =
        selection.isCollapsed ? selection.start - 1 : selection.start;

    final newText = selection.isCollapsed
        ? text.replaceRange(selection.start - 1, selection.start, '')
        : text.replaceRange(selection.start, selection.end, '');

    activeController.text = newText;
    activeController.selection = TextSelection.fromPosition(
      TextPosition(offset: newPosition >= 0 ? newPosition : 0),
    );

    // Notify the BLoC of the change
    if (_expressionFocusNode.hasFocus) {
      _bloc.add(ExpressionChanged(activeController.text));
    } else {
      _bloc.add(LabelChanged(activeController.text));
    }
  }

  void _onCalculate() {
    // Hide the keyboard first for a smoother UI transition
    FocusScope.of(context).unfocus();
    _bloc.add(CommitTransaction());
  }


  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isKeyboardVisible,
      onPopInvokedWithResult: (bool didPop, dynamic _) {
        if (didPop) {
          return;
        }
        FocusScope.of(context).unfocus();
      },
      child: BlocProvider.value(
        value: _bloc,
        // --- WRAP THE GestureDetector WITH A BlocListener ---
        child: BlocListener<LedgerPageBloc, LedgerPageState>(
          // Only listen for changes to the errorMessage property
          listenWhen: (previous, current) =>
              previous.errorMessage != current.errorMessage &&
              current.errorMessage != null,
          listener: (context, state) {
            // Show a SnackBar when a new error message is emitted
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.redAccent,
              ),
            );
          },
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Scaffold(
              appBar: AppBar(
                title: BlocBuilder<LedgerPageBloc, LedgerPageState>(
                  builder: (context, state) {
                    return Text(state.breadcrumbPath.isNotEmpty
                        ? state.breadcrumbPath.last.name
                        : 'Ledger');
                  },
                ),
              ),
              body: Stack(
                children: [
                  // ... The rest of the body (Column, etc.) remains unchanged
                  Column(
                    children: [
                      Expanded(
                        child: LedgerView(
                          scrollController: _scrollController,
                          labelController: _labelController,
                          labelFocusNode: _labelFocusNode,
                          expressionController: _expressionController,
                          expressionFocusNode: _expressionFocusNode,
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                        height: _isKeyboardVisible ? 280 : 0,
                        child: CustomKeyboard(
                          controller: _keyboardController,
                          mode: KeyboardMode.ledger,
                          onCharacterAppend: _onCharacterAppend,
                          onDelete: _onDelete,
                          onCalculate: _onCalculate,
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    bottom: _isKeyboardVisible
                        ? 280
                        : 0,
                    left: 0,
                    right: 0,
                    child: const AutocompleteSuggestionList(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LedgerView extends StatelessWidget {
  final ScrollController scrollController;
  final TextEditingController labelController;
  final FocusNode labelFocusNode;
  final TextEditingController expressionController;
  final FocusNode expressionFocusNode;

  const LedgerView({
    super.key,
    required this.scrollController,
    required this.labelController,
    required this.labelFocusNode,
    required this.expressionController,
    required this.expressionFocusNode,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LedgerPageBloc, LedgerPageState>(
      builder: (context, state) {
        if (state.status == LedgerPageStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == LedgerPageStatus.failure) {
          return Center(
              child: Text('Failed to load page: ${state.errorMessage ?? ''}'));
        }

        return SingleChildScrollView(
          controller: scrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BreadcrumbBar(path: state.breadcrumbPath),
              if (state.childPages.isNotEmpty)
                _SubTopicsSection(
                  childPages: state.childPages,
                  childrenMap: state.childrenMap,
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: Column(
                  children: [
                    ...state.transactions
                        .map((tx) => TransactionCard(transaction: tx)),
                    NewTransactionInputCard(
                      labelController: labelController,
                      labelFocusNode: labelFocusNode,
                      expressionController: expressionController,
                      expressionFocusNode: expressionFocusNode,
                      onTemplateButtonPressed: () async {
                        // Unfocus any text fields before navigating
                        FocusScope.of(context).unfocus();

                        // Navigate to the browser and wait for a result.
                        // The result will be the `Template` object that the user tapped.
                        final selectedTemplate =
                            await Navigator.of(context).push<Template>(
                          MaterialPageRoute(
                            builder: (_) => const TemplateBrowserPage(),
                          ),
                        );

                        // If the user selected a template (i.e., didn't just press the back button)
                        if (selectedTemplate != null) {
                          // Dispatch the event to the BLoC to update the input fields.
                          context.read<LedgerPageBloc>().add(
                                ApplyTemplateToInput(
                                  expression: selectedTemplate.expression,
                                  label: selectedTemplate.label,
                                ),
                              );
                        }
                      },
                      // --- END OF NEW LOGIC ---
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// --- File: features\pages\presentation\pages\ledger_page.dart ---

// ... (imports and _LedgerPageState are unchanged)

class _SubTopicsSection extends StatelessWidget {
  final List<Page> childPages;
  final Map<String, List<Page>> childrenMap;

  const _SubTopicsSection({
    required this.childPages,
    required this.childrenMap,
  });

  @override
  Widget build(BuildContext context) {
    // --- READ EXPANDED STATE FROM THE LEDGERPAGES'S BLOC ---
    final expandedIds =
        context.watch<LedgerPageBloc>().state.expandedSubTopicIds;

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Text(
              'Sub-Topics',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54),
            ),
          ),
          ...childPages.map((page) {
            return RecursivePageTile(
              page: page,
              childrenMap: childrenMap,
              depth: 0,
              // --- UPDATE: Provide state and callback from LedgerPageBloc ---
              expandedPageIds: expandedIds,
              onToggleExpansion: (pageId) {
                context
                    .read<LedgerPageBloc>()
                    .add(ToggleSubTopicExpansion(pageId));
              },
            );
          }),
          const Divider(height: 24, thickness: 1),
        ],
      ),
    );
  }
}
