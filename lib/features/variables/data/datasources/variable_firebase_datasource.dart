// --- File: features\variables\data\datasources\variable_firebase_datasource.dart ---

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/variable_model.dart';

abstract class VariableFirebaseDataSource {
  Future<VariableModel> getVariableByName(
      {required String userId, required String name});
  Future<List<VariableModel>> getAllVariables({required String userId});
  Future<void> createOrUpdateVariable(
      {required String userId, required String name, required double value});
  Future<void> deleteVariable(
      {required String userId, required String variableId});
}

class VariableFirebaseDataSourceImpl implements VariableFirebaseDataSource {
  final FirebaseFirestore firestore;

  VariableFirebaseDataSourceImpl({required this.firestore});

  /// A helper to get the user-specific collection reference for variables.
  CollectionReference _variablesCollection(String userId) =>
      firestore.collection('users').doc(userId).collection('variables');

  @override
  Future<VariableModel> getVariableByName(
      {required String userId, required String name}) async {
    final querySnapshot = await _variablesCollection(userId)
        .where('name', isEqualTo: name)
        .limit(1)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      final doc = querySnapshot.docs.first;
      return VariableModel.fromSnapshot(doc);
    } else {
      throw Exception('Variable with name "$name" not found.');
    }
  }

  @override
  Future<List<VariableModel>> getAllVariables({required String userId}) async {
    final querySnapshot = await _variablesCollection(userId).get();
    return querySnapshot.docs
        .map((doc) => VariableModel.fromSnapshot(doc))
        .toList();
  }

  @override
  Future<void> createOrUpdateVariable(
      {required String userId,
      required String name,
      required double value}) async {
    final querySnapshot = await _variablesCollection(userId)
        .where('name', isEqualTo: name)
        .limit(1)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      // Variable exists, update it.
      final docId = querySnapshot.docs.first.id;
      await _variablesCollection(userId)
          .doc(docId)
          .update({'currentValue': value});
    } else {
      // Variable does not exist, create it.
      await _variablesCollection(userId)
          .add({'name': name, 'currentValue': value});
    }
  }

  @override
  Future<void> deleteVariable(
      {required String userId, required String variableId}) async {
    await _variablesCollection(userId).doc(variableId).delete();
  }
}
