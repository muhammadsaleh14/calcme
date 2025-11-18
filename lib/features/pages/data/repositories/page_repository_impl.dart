// --- File: features\pages\data\repositories\page_repository_impl.dart ---

import 'package:calcme/features/pages/domain/entities/transaction_object.dart';
import '../../domain/entities/page.dart';
import '../../domain/repositories/page_repository.dart';
import '../datasources/page_firebase_datasource.dart';

class PageRepositoryImpl implements PageRepository {
  final PageFirebaseDataSource dataSource;

  PageRepositoryImpl({required this.dataSource});

  @override
  Future<List<Page>> getAllPages() => dataSource.getAllPages();

  // IMPLEMENT THE NEW METHOD
  @override
  Future<Page> getPageById(String pageId) => dataSource.getPageById(pageId);

  @override
  Future<void> createPage({required String name, String? parentPageId}) =>
      dataSource.createPage(name: name, parentPageId: parentPageId);

  @override
  Future<void> updatePageName(
          {required String pageId, required String newName}) =>
      dataSource.updatePageName(pageId: pageId, newName: newName);

  @override
  Future<void> deletePage({required String pageId}) =>
      dataSource.deletePage(pageId: pageId);
  // ... (other existing methods are unchanged)
  @override
  Future<List<TransactionObject>> getTransactionsForPage(String pageId) =>
      dataSource.getTransactionsForPage(pageId);

  @override
  Future<List<Page>> getPagesByParentId(String parentId) =>
      dataSource.getPagesByParentId(parentId);

  @override
  Future<void> addTransactionToPage({
    required String pageId,
    required TransactionObject transaction,
  }) =>
      dataSource.addTransactionToPage(pageId: pageId, transaction: transaction);
  @override
  Future<void> updateTransaction({
    required String pageId,
    required TransactionObject transaction,
  }) =>
      dataSource.updateTransaction(pageId: pageId, transaction: transaction);

  @override
  Future<List<String>> getOperandLabelSuggestions() =>
      dataSource.getOperandLabelSuggestions();

  @override
  Future<void> addOperandLabelSuggestion(String label) =>
      dataSource.addOperandLabelSuggestion(label);
  @override
  Future<List<TransactionObject>> getAllTransactions() =>
      dataSource.getAllTransactions(); // <-- ADD THIS
}
