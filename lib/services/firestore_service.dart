import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notebook.dart';
import '../models/note_page.dart';
import '../models/flashcard_deck.dart';
import '../models/flashcard.dart';
import '../models/daily_stats.dart';

/// Centraliza todo o acesso ao Firestore. Cada usuário só enxerga
/// seus próprios dados, guardados em users/{uid}/...
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String uid;

  FirestoreService(this.uid);

  CollectionReference<Map<String, dynamic>> get _notebooksRef =>
      _db.collection('users').doc(uid).collection('notebooks');

  CollectionReference<Map<String, dynamic>> _pagesRef(String notebookId) =>
      _notebooksRef.doc(notebookId).collection('pages');

  CollectionReference<Map<String, dynamic>> get _decksRef =>
      _db.collection('users').doc(uid).collection('decks');

  CollectionReference<Map<String, dynamic>> _flashcardsRef(String deckId) =>
      _decksRef.doc(deckId).collection('flashcards');

  CollectionReference<Map<String, dynamic>> get _statsRef =>
      _db.collection('users').doc(uid).collection('dailyStats');

  // ---------------- CADERNOS ----------------

  Stream<List<Notebook>> notebooksStream() {
    return _notebooksRef.orderBy('createdAt', descending: true).snapshots().map(
          (snap) => snap.docs.map((d) => Notebook.fromMap(d.id, d.data())).toList(),
        );
  }

  Future<void> createNotebook(String title) {
    return _notebooksRef.add(
      Notebook(id: '', title: title, createdAt: DateTime.now()).toMap(),
    );
  }

  Future<void> renameNotebook(String id, String newTitle) {
    return _notebooksRef.doc(id).update({'title': newTitle});
  }

  Future<void> deleteNotebook(String id) async {
    final pages = await _pagesRef(id).get();
    for (final doc in pages.docs) {
      await doc.reference.delete();
    }
    await _notebooksRef.doc(id).delete();
  }

  // ---------------- FOLHAS (páginas) ----------------

  Stream<List<NotePage>> pagesStream(String notebookId) {
    return _pagesRef(notebookId).orderBy('updatedAt', descending: true).snapshots().map(
          (snap) => snap.docs.map((d) => NotePage.fromMap(d.id, notebookId, d.data())).toList(),
        );
  }

  Future<String> createPage(String notebookId, String title) async {
    final ref = await _pagesRef(notebookId).add(
      NotePage(id: '', notebookId: notebookId, title: title, content: '', updatedAt: DateTime.now()).toMap(),
    );
    await logNoteCreated();
    return ref.id;
  }

  Future<void> updatePage(String notebookId, String pageId, {String? title, String? content}) {
    final data = <String, dynamic>{'updatedAt': Timestamp.fromDate(DateTime.now())};
    if (title != null) data['title'] = title;
    if (content != null) data['content'] = content;
    return _pagesRef(notebookId).doc(pageId).update(data);
  }

  Future<void> deletePage(String notebookId, String pageId) {
    return _pagesRef(notebookId).doc(pageId).delete();
  }

  // ---------------- DECKS (organização de flashcards) ----------------

  Stream<List<FlashcardDeck>> decksStream() {
    return _decksRef.orderBy('createdAt', descending: true).snapshots().map(
          (snap) => snap.docs.map((d) => FlashcardDeck.fromMap(d.id, d.data())).toList(),
        );
  }

  Future<void> createDeck(String title, String description) {
    return _decksRef.add(
      FlashcardDeck(id: '', title: title, description: description, createdAt: DateTime.now()).toMap(),
    );
  }

  Future<void> deleteDeck(String id) async {
    final cards = await _flashcardsRef(id).get();
    for (final doc in cards.docs) {
      await doc.reference.delete();
    }
    await _decksRef.doc(id).delete();
  }

  // ---------------- FLASHCARDS ----------------

  Stream<List<Flashcard>> flashcardsStream(String deckId) {
    return _flashcardsRef(deckId).orderBy('createdAt', descending: true).snapshots().map(
          (snap) => snap.docs.map((d) => Flashcard.fromMap(d.id, deckId, d.data())).toList(),
        );
  }

  Future<void> createFlashcard(String deckId, String question, String answer) {
    return _flashcardsRef(deckId).add(
      Flashcard(id: '', deckId: deckId, question: question, answer: answer, createdAt: DateTime.now()).toMap(),
    );
  }

  Future<void> deleteFlashcard(String deckId, String cardId) {
    return _flashcardsRef(deckId).doc(cardId).delete();
  }

  // ---------------- RELATÓRIOS (estatísticas diárias) ----------------

  String _dateId(DateTime d) {
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> _incrementStat(String field, num amount) {
    final id = _dateId(DateTime.now());
    return _statsRef.doc(id).set({
      field: FieldValue.increment(amount),
      'date': id,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    }, SetOptions(merge: true));
  }

  /// Chame ao concluir um ciclo de foco do Pomodoro (em minutos).
  Future<void> logFocusMinutes(int minutes) => _incrementStat('focusMinutes', minutes);

  /// Chame ao concluir uma pausa (curta ou longa) do Pomodoro (em minutos).
  Future<void> logBreakMinutes(int minutes) => _incrementStat('breakMinutes', minutes);

  /// Chame quando o usuário revela a resposta de um flashcard (estudou o cartão).
  Future<void> logFlashcardReviewed() => _incrementStat('flashcardsReviewed', 1);

  /// Chamado automaticamente por createPage() ao criar uma nova folha de anotação.
  Future<void> logNoteCreated() => _incrementStat('notesCreated', 1);

  /// Estatísticas dos últimos [days] dias (mais recente primeiro).
  Stream<List<DailyStats>> dailyStatsStream({int days = 7}) {
    final start = DateTime.now().subtract(Duration(days: days - 1));
    final startId = _dateId(DateTime(start.year, start.month, start.day));
    return _statsRef
        .where('date', isGreaterThanOrEqualTo: startId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => DailyStats.fromMap(d.id, d.data())).toList());
  }
}
