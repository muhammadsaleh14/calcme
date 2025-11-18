// --- File: features\pages\data\datasources\page_firebase_datasource.dart ---

import 'package:calcme/features/pages/data/models/transaction_object_model.dart';
import 'package:calcme/features/pages/domain/entities/transaction_object.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/page_model.dart';

abstract class PageFirebaseDataSource {
  Future<List<PageModel>> getAllPages();
  // ADD THIS METHOD SIGNATURE
  Future<PageModel> getPageById(String pageId);
  Future<void> createPage({required String name, String? parentPageId});
  Future<List<PageModel>> getPagesByParentId(String parentId);
  Future<List<TransactionObjectModel>> getTransactionsForPage(String pageId);
  Future<void> updatePageName(
      {required String pageId, required String newName});
  Future<void> deletePage({required String pageId});
  Future<void> addTransactionToPage({
    required String pageId,
    required TransactionObject transaction,
  });
  Future<void> updateTransaction({
    required String pageId,
    required TransactionObject transaction,
  });
  Future<List<String>> getOperandLabelSuggestions();
  Future<void> addOperandLabelSuggestion(String label);
   Future<List<TransactionObjectModel>> getAllTransactions();
}

class PageFirebaseDataSourceImpl implements PageFirebaseDataSource {
  final FirebaseFirestore firestore;

  PageFirebaseDataSourceImpl({required this.firestore});

  @override
  Future<List<TransactionObjectModel>> getAllTransactions() async {
    final snapshot = await firestore
        .collectionGroup('transactions')
        .orderBy('createdAt', descending: true) // Newest first
        .get();
    return snapshot.docs
        .map((doc) => TransactionObjectModel.fromSnapshot(doc))
        .toList();
  }

  // --- IMPLEMENT THE NEW METHODS ---
  @override
  Future<List<String>> getOperandLabelSuggestions() async {
    final docSnapshot =
        await firestore.collection('suggestions').doc('operandLabels').get();
    if (docSnapshot.exists) {
      // The document stores the labels in a field called 'labels' which is an array
      final data = docSnapshot.data() as Map<String, dynamic>;
      return List<String>.from(data['labels'] ?? []);
    }
    return [];
  }

  @override
  Future<void> addOperandLabelSuggestion(String label) async {
    // Use FieldValue.arrayUnion to add the label to the array only if it's not
    // already present. This is an atomic and efficient operation.
    await firestore.collection('suggestions').doc('operandLabels').set({
      'labels': FieldValue.arrayUnion([label])
    }, SetOptions(merge: true)); // Use merge to avoid overwriting the doc
  }

  // ... (existing getAllPages is unchanged)
  @override
  Future<List<PageModel>> getAllPages() async {
    final snapshot = await firestore.collection('pages').get();
    return snapshot.docs.map((doc) => PageModel.fromSnapshot(doc)).toList();
  }

  // IMPLEMENT THE NEW METHOD
  @override
  Future<PageModel> getPageById(String pageId) async {
    final docSnapshot = await firestore.collection('pages').doc(pageId).get();
    if (docSnapshot.exists) {
      return PageModel.fromSnapshot(docSnapshot);
    } else {
      throw Exception('Page with ID "$pageId" not found.');
    }
  }

  @override
  Future<List<PageModel>> getPagesByParentId(String parentId) async {
    final snapshot = await firestore
        .collection('pages')
        .where('parentPageId', isEqualTo: parentId)
        .get();
    return snapshot.docs.map((doc) => PageModel.fromSnapshot(doc)).toList();
  }

  // ... (other existing methods are unchanged)
  @override
  Future<void> createPage({required String name, String? parentPageId}) async {
    await firestore.collection('pages').add({
      'name': name,
      'parentPageId': parentPageId,
    });
  }

  @override
  Future<void> updatePageName(
      {required String pageId, required String newName}) async {
    await firestore.collection('pages').doc(pageId).update({'name': newName});
  }

  @override
  Future<void> deletePage({required String pageId}) async {
    // This calls the recursive helper to ensure all children are deleted first.
    await _deleteChildrenRecursive(pageId);
    // Finally, delete the parent page itself.
    await firestore.collection('pages').doc(pageId).delete();
  }

  // This is the crucial cascading delete logic.
  Future<void> _deleteChildrenRecursive(String parentId) async {
    // 1. Find all direct children of the current page.
    final querySnapshot = await firestore
        .collection('pages')
        .where('parentPageId', isEqualTo: parentId)
        .get();

    // 2. For each child, call this function again.
    // This creates a chain that goes to the deepest part of the tree first.
    for (final doc in querySnapshot.docs) {
      await _deleteChildrenRecursive(doc.id);
      // 3. After its children are deleted, delete the child itself.
      await firestore.collection('pages').doc(doc.id).delete();
    }
  }

  @override
  Future<List<TransactionObjectModel>> getTransactionsForPage(
      String pageId) async {
    final snapshot = await firestore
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
    required String pageId,
    required TransactionObject transaction,
  }) async {
    await firestore
        .collection('pages')
        .doc(pageId)
        .collection('transactions')
        .add(TransactionObjectModel.toMap(transaction));
  }

  @override
  Future<void> updateTransaction({
    required String pageId,
    required TransactionObject transaction,
  }) async {
    print('Updating transaction with ID: ${transaction.operandLabels}');
    await firestore
        .collection('pages')
        .doc(pageId)
        .collection('transactions')
        .doc(transaction.id) // Use the transaction's own ID to find it
        .update(TransactionObjectModel.toMap(transaction));
  }
}
