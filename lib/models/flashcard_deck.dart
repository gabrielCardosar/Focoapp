import 'package:cloud_firestore/cloud_firestore.dart';

/// Representa uma "organização" de flashcards, ex: "Flashcard para estudar Inglês".
class FlashcardDeck {
  final String id;
  final String title;
  final String description;
  final DateTime createdAt;

  FlashcardDeck({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
  });

  factory FlashcardDeck.fromMap(String id, Map<String, dynamic> map) {
    return FlashcardDeck(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
