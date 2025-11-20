import 'package:calcme/features/auth/domain/repositories/auth_repository.dart';
import 'package:calcme/features/pages/domain/entities/transaction_object.dart';
import '../../domain/entities/page.dart';
import '../../domain/repositories/page_repository.dart';
import '../datasources/page_firebase_datasource.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PageRepositoryImpl implements PageRepository {
  final PageFirebaseDataSource dataSource;
  final AuthRepository authRepository;

  PageRepositoryImpl({required this.dataSource, required this.authRepository});

  String _getUserId() {
    // This is a simplified way to get the current user synchronously.
    // In a production app with complex logic, you might listen to the stream.
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception(
          'User is not authenticated. Cannot perform data operations.');
    }
    return user.uid;
  }

  @override
  Future<List<Page>> getAllPages() =>
      dataSource.getAllPages(userId: _getUserId());

  @override
  Future<Page> getPageById(String pageId) =>
      dataSource.getPageById(userId: _getUserId(), pageId: pageId);

  @override
  Future<void> createPage({required String name, String? parentPageId}) =>
      dataSource.createPage(
          userId: _getUserId(), name: name, parentPageId: parentPageId);

  @override
  Future<void> updatePageName(
          {required String pageId, required String newName}) =>
      dataSource.updatePageName(
          userId: _getUserId(), pageId: pageId, newName: newName);

  @override
  Future<void> deletePage({required String pageId}) =>
      dataSource.deletePage(userId: _getUserId(), pageId: pageId);

  @override
  Future<List<TransactionObject>> getTransactionsForPage(String pageId) =>
      dataSource.getTransactionsForPage(userId: _getUserId(), pageId: pageId);

  @override
  Future<List<Page>> getPagesByParentId(String parentId) =>
      dataSource.getPagesByParentId(userId: _getUserId(), parentId: parentId);

  @override
  Future<void> addTransactionToPage({
    required String pageId,
    required TransactionObject transaction,
  }) =>
      dataSource.addTransactionToPage(
          userId: _getUserId(), pageId: pageId, transaction: transaction);

  @override
  Future<void> updateTransaction({
    required String pageId,
    required TransactionObject transaction,
  }) =>
      dataSource.updateTransaction(
          userId: _getUserId(), pageId: pageId, transaction: transaction);

  @override
  Future<List<String>> getOperandLabelSuggestions() =>
      dataSource.getOperandLabelSuggestions(userId: _getUserId());

  @override
  Future<void> addOperandLabelSuggestion(String label) =>
      dataSource.addOperandLabelSuggestion(userId: _getUserId(), label: label);

  @override
  Future<List<TransactionObject>> getAllTransactions() =>
      dataSource.getAllTransactions(userId: _getUserId());
}
