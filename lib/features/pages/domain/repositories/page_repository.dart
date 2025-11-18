// --- File: features\pages\domain\repositories\page_repository.dart ---

import '../entities/page.dart';
import '../entities/transaction_object.dart';

abstract class PageRepository {
  Future<List<Page>> getAllPages();
  Future<List<TransactionObject>> getAllTransactions();
  Future<Page> getPageById(String pageId);
  Future<List<Page>> getPagesByParentId(String parentId);
  Future<void> createPage({required String name, String? parentPageId});

  Future<List<String>> getOperandLabelSuggestions();
  Future<void> addOperandLabelSuggestion(String label);

  // ADD THESE TWO METHODS
  Future<void> updatePageName(
      {required String pageId, required String newName});
  Future<void> deletePage({required String pageId});

  Future<List<TransactionObject>> getTransactionsForPage(String pageId);
  Future<void> addTransactionToPage({
    required String pageId,
    required TransactionObject transaction,
  });
   Future<void> updateTransaction({
    required String pageId,
    required TransactionObject transaction,
  });
}
