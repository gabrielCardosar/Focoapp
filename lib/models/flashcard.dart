import 'package:cloud_firestore/cloud_firestore.dart';

class Flashcard {
  final String id;
  final String deckId;
  final String question;
  final String answer;
  final DateTime createdAt;

  Flashcard({
    required this.id,
    required this.deckId,
    required this.question,
    required this.answer,
    required this.createdAt,
  });

  factory Flashcard.fromMap(String id, String deckId, Map<String, dynamic> map) {
    return Flashcard(
      id: id,
      deckId: deckId,
      question: map['question'] ?? '',
      answer: map['answer'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'question': question,
      'answer': answer,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
