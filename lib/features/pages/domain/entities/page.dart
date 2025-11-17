import 'package:equatable/equatable.dart';

class Page extends Equatable {
  final String id;
  final String name;
  final String? parentPageId; // Null for top-level topics

  const Page({
    required this.id,
    required this.name,
    this.parentPageId,
  });

  @override
  List<Object?> get props => [id, name, parentPageId];
}
