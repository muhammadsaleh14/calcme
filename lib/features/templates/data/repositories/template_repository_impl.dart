import 'package:calcme/features/auth/domain/repositories/auth_repository.dart';
import 'package:calcme/features/templates/data/datasources/template_firebase_datasource.dart';
import 'package:calcme/features/templates/data/models/template_model.dart';
import 'package:calcme/features/templates/domain/entities/template.dart';
import 'package:calcme/features/templates/domain/repositories/template_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TemplateRepositoryImpl implements TemplateRepository {
  final TemplateFirebaseDataSource dataSource;
  final AuthRepository authRepository;

  TemplateRepositoryImpl({required this.dataSource, required this.authRepository});

  String _getUserId() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User is not authenticated.');
    }
    return user.uid;
  }

  @override
  Future<void> createTemplate(
      {required String name, required String expression, String? label}) async {
    final templateData = {
      'name': name,
      'expression': expression,
      'label': label,
      'createdAt': Timestamp.now(),
    };
    await dataSource.createTemplate(
        userId: _getUserId(), data: templateData);
  }

  @override
  Future<void> deleteTemplate({required String templateId}) async {
    await dataSource.deleteTemplate(userId: _getUserId(), templateId: templateId);
  }

  @override
  Future<List<Template>> getAllTemplates() async {
    final docs = await dataSource.getAllTemplates(userId: _getUserId());
    return docs.map((doc) => TemplateModel.fromSnapshot(doc)).toList();
  }
}