// --- File: features/pages/presentation/bloc/all_transactions_bloc.dart ---

import 'package:calcme/features/pages/domain/entities/page.dart';
import 'package:calcme/features/pages/domain/entities/transaction_object.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/page_repository.dart';
import 'all_transactions_event.dart';
import 'all_transactions_state.dart';

class AllTransactionsBloc
    extends Bloc<AllTransactionsEvent, AllTransactionsState> {
  final PageRepository _pageRepository;

  AllTransactionsBloc({required PageRepository pageRepository})
      : _pageRepository = pageRepository,
        super(const AllTransactionsState()) {
    on<LoadAllTransactions>(_onLoadAllTransactions);
  }

  Future<void> _onLoadAllTransactions(
      LoadAllTransactions event, Emitter<AllTransactionsState> emit) async {
    emit(state.copyWith(status: AllTransactionsStatus.loading));
    try {
      final results = await Future.wait([
        _pageRepository.getAllTransactions(),
        _pageRepository.getAllPages(),
      ]);

      final transactions = results[0] as List<TransactionObject>;
      final pages = results[1] as List<Page>;

      emit(state.copyWith(
        status: AllTransactionsStatus.success,
        transactions: transactions,
        pages: pages,
        // Store the filter criteria in the state
        filterByVariableName: event.filterByVariableName,
      ));
    } catch (e) {
      emit(state.copyWith(
          status: AllTransactionsStatus.failure, errorMessage: e.toString()));
    }
  }
}
