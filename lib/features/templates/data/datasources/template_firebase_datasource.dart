import 'package:cloud_firestore/cloud_firestore.dart';

abstract class TemplateFirebaseDataSource {
  Future<List<DocumentSnapshot>> getAllTemplates({required String userId});
  Future<void> createTemplate(
      {required String userId, required Map<String, dynamic> data});
  Future<void> deleteTemplate(
      {required String userId, required String templateId});
}

class TemplateFirebaseDataSourceImpl implements TemplateFirebaseDataSource {
  final FirebaseFirestore firestore;

  TemplateFirebaseDataSourceImpl({required this.firestore});

  CollectionReference _templatesCollection(String userId) =>
      firestore.collection('users').doc(userId).collection('templates');

  @override
  Future<void> createTemplate(
      {required String userId, required Map<String, dynamic> data}) async {
    await _templatesCollection(userId).add(data);
  }

  @override
  Future<void> deleteTemplate(
      {required String userId, required String templateId}) async {
    await _templatesCollection(userId).doc(templateId).delete();
  }

  @override
  Future<List<DocumentSnapshot>> getAllTemplates(
      {required String userId}) async {
    final snapshot = await _templatesCollection(userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs;
  }
}