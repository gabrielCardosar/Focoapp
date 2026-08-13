import 'package:cloud_firestore/cloud_firestore.dart';

class Notebook {
  final String id;
  final String title;
  final DateTime createdAt;

  Notebook({required this.id, required this.title, required this.createdAt});

  factory Notebook.fromMap(String id, Map<String, dynamic> map) {
    return Notebook(
      id: id,
      title: map['title'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
