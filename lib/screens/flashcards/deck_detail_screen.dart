import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/flashcard.dart';
import '../../models/flashcard_deck.dart';
import '../../services/firestore_service.dart';
import 'add_flashcard_screen.dart';
import 'study_screen.dart';

class DeckDetailScreen extends StatelessWidget {
  final String uid;
  final FlashcardDeck deck;

  const DeckDetailScreen({super.key, required this.uid, required this.deck});

  void _confirmDeleteFlashcard(BuildContext context, FirestoreService service, Flashcard card) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir flashcard?'),
        content: Text('Tem certeza que deseja excluir "${card.question}"? Essa ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              service.deleteFlashcard(deck.id, card.id);
              Navigator.pop(dialogContext);
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService(uid);
    return Scaffold(
      appBar: AppBar(
        title: Text(deck.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_circle_outline),
            tooltip: 'Estudar',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => StudyScreen(uid: uid, deck: deck)),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddFlashcardScreen(uid: uid, deckId: deck.id)),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Adicionar flashcards'),
      ),
      body: StreamBuilder<List<Flashcard>>(
        stream: service.flashcardsStream(deck.id),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: AppColors.black));
          }
          final cards = snapshot.data!;
          if (cards.isEmpty) {
            return Center(
              child: Text(
                'Nenhum flashcard ainda.\nToque em "Adicionar flashcards".',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: cards.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final card = cards[index];
              return ListTile(
                title: Text(card.question, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(card.answer),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDeleteFlashcard(context, service, card),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
