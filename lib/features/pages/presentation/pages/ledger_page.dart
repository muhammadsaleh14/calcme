// --- File: features\pages\presentation\pages\ledger_page.dart ---

import 'package:calcme/app/di/injector.dart';
import 'package:calcme/features/common/widgets/custom_keyboard.dart';
import 'package:calcme/features/common/widgets/custom_keyboard_controller.dart';
import 'package:calcme/features/pages/domain/entities/page.dart';
import 'package:calcme/features/pages/presentation/widgets/autocomplete_suggestion_list.dart';
import 'package:calcme/features/pages/presentation/widgets/breadcrumb_bar.dart';
import 'package:calcme/features/pages/presentation/widgets/new_transaction_input_card.dart';
import 'package:calcme/features/pages/presentation/widgets/transaction_card.dart';
import 'package:flutter/material.dart' hide Page;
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
  final _scrollController = ScrollController(); // Controller for scrolling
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
      }
      if (_labelController.text != state.currentLabel) {
        _labelController.text = state.currentLabel;
      }
    });
  }

  void _onFocusChange() {
    final hasFocus = _labelFocusNode.hasFocus || _expressionFocusNode.hasFocus;

    // Use the controller to set the correct keyboard view
    if (_labelFocusNode.hasFocus) {
      _keyboardController.showAlphabeticalView();
    } else if (_expressionFocusNode.hasFocus) {
      _keyboardController.showNumericView();
    }

    if (hasFocus != _isKeyboardVisible) {
      setState(() {
        _isKeyboardVisible = hasFocus;
        if (_isKeyboardVisible) {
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

    final newText = selection.isCollapsed
        ? text.replaceRange(selection.start - 1, selection.start, '')
        : text.replaceRange(selection.start, selection.end, '');
    activeController.text = newText;
    activeController.selection = TextSelection.fromPosition(
      TextPosition(offset: selection.start - (selection.isCollapsed ? 1 : 0)),
    );

    if (_expressionFocusNode.hasFocus) {
      _bloc.add(ExpressionChanged(activeController.text));
    } else {
      _bloc.add(LabelChanged(activeController.text));
    }
  }

  void _onCalculate() {
    _bloc.add(CommitTransaction());
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // This part remains the same: the pop is only allowed if the keyboard is not visible.
      canPop: !_isKeyboardVisible,

      // --- THIS IS THE UPDATED, NON-DEPRECATED CALLBACK ---
      // We now use onPopInvokedWithResult and simply ignore the second parameter.
      onPopInvokedWithResult: (bool didPop, dynamic _) {
        // The logic inside the callback remains identical.
        // If the pop was successful (meaning the keyboard was already hidden),
        // we don't need to do anything.
        if (didPop) {
          return;
        }

        // If the pop was prevented, our custom action is to hide the keyboard.
        FocusScope.of(context).unfocus();
      },
      child: BlocProvider.value(
        value: _bloc,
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
            // REMOVE the bottomSheet property.
            body: Stack(
              children: [
                // This Column contains the main content and the keyboard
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
                // This is the Autocomplete overlay, positioned above the keyboard
                Positioned(
                  bottom: _isKeyboardVisible
                      ? 280
                      : 0, // Position above the keyboard
                  left: 0,
                  right: 0,
                  child: const AutocompleteSuggestionList(),
                ),
              ],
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
                _SubTopicsSection(childPages: state.childPages),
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
                    ),
                    // Add padding to the bottom to ensure the last item can
                    // scroll up and be visible above the keyboard space.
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

class _SubTopicsSection extends StatelessWidget {
  final List<Page> childPages;

  const _SubTopicsSection({required this.childPages});

  @override
  Widget build(BuildContext context) {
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
            return Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              margin: const EdgeInsets.symmetric(vertical: 4.0),
              child: ListTile(
                leading:
                    const Icon(Icons.description_outlined, color: Colors.grey),
                title: Text(page.name),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => LedgerPage(pageId: page.id),
                    ),
                  );
                },
              ),
            );
          }),
          const Divider(height: 24, thickness: 1),
        ],
      ),
    );
  }
}
