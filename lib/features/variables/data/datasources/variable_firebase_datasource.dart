// --- File: features\variables\data\datasources\variable_firebase_datasource.dart ---

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/variable_model.dart';

abstract class VariableFirebaseDataSource {
  Future<VariableModel> getVariableByName(String name);
  Future<List<VariableModel>> getAllVariables();
  Future<void> createOrUpdateVariable(
      {required String name, required double value});
  // ADD THIS METHOD SIGNATURE
  Future<void> deleteVariable({required String variableId});
}

class VariableFirebaseDataSourceImpl implements VariableFirebaseDataSource {
  final FirebaseFirestore firestore;

  VariableFirebaseDataSourceImpl({required this.firestore});

  // ... (existing methods are unchanged)
  @override
  Future<VariableModel> getVariableByName(String name) async {
    final querySnapshot = await firestore
        .collection('variables')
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
  Future<List<VariableModel>> getAllVariables() async {
    final querySnapshot = await firestore.collection('variables').get();
    return querySnapshot.docs
        .map((doc) => VariableModel.fromSnapshot(doc))
        .toList();
  }

  @override
  Future<void> createOrUpdateVariable(
      {required String name, required double value}) async {
    final querySnapshot = await firestore
        .collection('variables')
        .where('name', isEqualTo: name)
        .limit(1)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      final docId = querySnapshot.docs.first.id;
      await firestore
          .collection('variables')
          .doc(docId)
          .update({'currentValue': value});
    } else {
      await firestore
          .collection('variables')
          .add({'name': name, 'currentValue': value});
    }
  }

  // IMPLEMENT THE NEW METHOD
  @override
  Future<void> deleteVariable({required String variableId}) async {
    await firestore.collection('variables').doc(variableId).delete();
  }
}
