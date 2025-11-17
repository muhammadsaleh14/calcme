import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/page.dart';

class PageModel extends Page {
  const PageModel({
    required super.id,
    required super.name,
    super.parentPageId,
  });

  factory PageModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PageModel(
      id: doc.id,
      name: data['name'] ?? '',
      parentPageId: data['parentPageId'],
    );
  }
}
