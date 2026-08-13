import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotePage {
  final String id;
  final String notebookId;
  final String title;
  final String content;
  final DateTime updatedAt;

  NotePage({
    required this.id,
    required this.notebookId,
    required this.title,
    required this.content,
    required this.updatedAt,
  });

  /// Extrai um texto simples (sem formatação) do conteúdo rico, para usar
  /// em prévias/listagens. Também funciona com notas antigas salvas como
  /// texto puro, antes do editor rico existir.
  String get plainTextPreview {
    try {
      final decoded = jsonDecode(content);
      if (decoded is List) {
        final buffer = StringBuffer();
        for (final op in decoded) {
          if (op is Map && op['insert'] is String) {
            buffer.write(op['insert']);
          }
        }
        return buffer.toString().trim();
      }
    } catch (_) {
      // Conteúdo não é JSON válido: assume texto puro (nota antiga).
    }
    return content.trim();
  }

  factory NotePage.fromMap(String id, String notebookId, Map<String, dynamic> map) {
    return NotePage(
      id: id,
      notebookId: notebookId,
      title: map['title'] ?? 'Sem título',
      content: map['content'] ?? '',
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
