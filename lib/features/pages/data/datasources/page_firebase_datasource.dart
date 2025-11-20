// --- File: features\pages\data\datasources\page_firebase_datasource.dart ---

import 'package:calcme/features/pages/data/models/transaction_object_model.dart';
import 'package:calcme/features/pages/domain/entities/transaction_object.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/page_model.dart';

abstract class PageFirebaseDataSource {
  Future<List<PageModel>> getAllPages({required String userId});
  Future<PageModel> getPageById(
      {required String userId, required String pageId});
  Future<void> createPage(
      {required String userId, required String name, String? parentPageId});
  Future<List<PageModel>> getPagesByParentId(
      {required String userId, required String parentId});
  Future<List<TransactionObjectModel>> getTransactionsForPage(
      {required String userId, required String pageId});
  Future<void> updatePageName(
      {required String userId,
      required String pageId,
      required String newName});
  Future<void> deletePage({required String userId, required String pageId});
  Future<void> addTransactionToPage({
    required String userId,
    required String pageId,
    required TransactionObject transaction,
  });
  Future<void> updateTransaction({
    required String userId,
    required String pageId,
    required TransactionObject transaction,
  });
  Future<List<String>> getOperandLabelSuggestions({required String userId});
  Future<void> addOperandLabelSuggestion(
      {required String userId, required String label});
  Future<List<TransactionObjectModel>> getAllTransactions(
      {required String userId});
}

class PageFirebaseDataSourceImpl implements PageFirebaseDataSource {
  final FirebaseFirestore firestore;

  PageFirebaseDataSourceImpl({required this.firestore});

  // A helper to get the user's document reference.
  DocumentReference _userDoc(String userId) =>
      firestore.collection('users').doc(userId);

  @override
  Future<List<TransactionObjectModel>> getAllTransactions(
      {required String userId}) async {
    // NOTE: A collectionGroup query scans across the entire database for collections
    // with a specific ID. Security is enforced by the `firestore.rules` file,
    // which ensures a user can only read transactions that are descendants
    // of their own /users/{userId} document.
    final snapshot = await firestore
        .collectionGroup('transactions')
        .orderBy('createdAt', descending: true)
        .get();

    // Although we fetch broadly, we filter client-side to be absolutely sure
    // we only process transactions belonging to the current user.
    // The parent of a transaction is 'transactions', its parent is '{pageId}',
    // its parent is 'pages', and its parent should be the user's doc.
    final userPath = _userDoc(userId).path;
    return snapshot.docs
        .where((doc) => doc.reference.path.startsWith('$userPath/'))
        .map((doc) => TransactionObjectModel.fromSnapshot(doc))
        .toList();
  }

  @override
  Future<List<String>> getOperandLabelSuggestions(
      {required String userId}) async {
    final docSnapshot = await _userDoc(userId)
        .collection('suggestions')
        .doc('operandLabels')
        .get();
    if (docSnapshot.exists) {
      final data = docSnapshot.data() as Map<String, dynamic>;
      return List<String>.from(data['labels'] ?? []);
    }
    return [];
  }

  @override
  Future<void> addOperandLabelSuggestion(
      {required String userId, required String label}) async {
    await _userDoc(userId).collection('suggestions').doc('operandLabels').set({
      'labels': FieldValue.arrayUnion([label])
    }, SetOptions(merge: true));
  }

  @override
  Future<List<PageModel>> getAllPages({required String userId}) async {
    final snapshot = await _userDoc(userId).collection('pages').get();
    return snapshot.docs.map((doc) => PageModel.fromSnapshot(doc)).toList();
  }

  @override
  Future<PageModel> getPageById(
      {required String userId, required String pageId}) async {
    final docSnapshot =
        await _userDoc(userId).collection('pages').doc(pageId).get();
    if (docSnapshot.exists) {
      return PageModel.fromSnapshot(docSnapshot);
    } else {
      throw Exception('Page with ID "$pageId" not found.');
    }
  }

  @override
  Future<List<PageModel>> getPagesByParentId(
      {required String userId, required String parentId}) async {
    final snapshot = await _userDoc(userId)
        .collection('pages')
        .where('parentPageId', isEqualTo: parentId)
        .get();
    return snapshot.docs.map((doc) => PageModel.fromSnapshot(doc)).toList();
  }

  @override
  Future<void> createPage(
      {required String userId,
      required String name,
      String? parentPageId}) async {
    await _userDoc(userId).collection('pages').add({
      'name': name,
      'parentPageId': parentPageId,
    });
  }

  @override
  Future<void> updatePageName(
      {required String userId,
      required String pageId,
      required String newName}) async {
    await _userDoc(userId)
        .collection('pages')
        .doc(pageId)
        .update({'name': newName});
  }

  @override
  Future<void> deletePage(
      {required String userId, required String pageId}) async {
    await _deleteChildrenRecursive(userId: userId, parentId: pageId);
    await _userDoc(userId).collection('pages').doc(pageId).delete();
  }

  Future<void> _deleteChildrenRecursive(
      {required String userId, required String parentId}) async {
    final querySnapshot = await _userDoc(userId)
        .collection('pages')
        .where('parentPageId', isEqualTo: parentId)
        .get();

    for (final doc in querySnapshot.docs) {
      await _deleteChildrenRecursive(userId: userId, parentId: doc.id);
      await _userDoc(userId).collection('pages').doc(doc.id).delete();
    }
  }

  @override
  Future<List<TransactionObjectModel>> getTransactionsForPage(
      {required String userId, required String pageId}) async {
    final snapshot = await _userDoc(userId)
        .collection('pages')
        .doc(pageId)
        .collection('transactions')
        .orderBy('createdAt', descending: false)
        .get();
    return snapshot.docs
        .map((doc) =>
            TransactionObjectModel.fromSnapshot(doc, parentPageId: pageId))
        .toList();
  }

  @override
  Future<void> addTransactionToPage({
    required String userId,
    required String pageId,
    required TransactionObject transaction,
  }) async {
    await _userDoc(userId)
        .collection('pages')
        .doc(pageId)
        .collection('transactions')
        .add(TransactionObjectModel.toMap(transaction));
  }

  @override
  Future<void> updateTransaction({
    required String userId,
    required String pageId,
    required TransactionObject transaction,
  }) async {
    await _userDoc(userId)
        .collection('pages')
        .doc(pageId)
        .collection('transactions')
        .doc(transaction.id)
        .update(TransactionObjectModel.toMap(transaction));
  }
}
