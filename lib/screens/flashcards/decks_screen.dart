import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/flashcard_deck.dart';
import '../../services/firestore_service.dart';
import 'deck_detail_screen.dart';

/// Tela de "organização" dos flashcards — o usuário cria grupos como
/// "Flashcard para estudar Inglês", e dentro de cada grupo adiciona os cartões.
class DecksScreen extends StatelessWidget {
  final String uid;
  const DecksScreen({super.key, required this.uid});

  Future<void> _createDeck(BuildContext context, FirestoreService service) async {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nova organização de flashcards'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Ex: Flashcard para estudar'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: const InputDecoration(hintText: 'Descrição (opcional)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Criar')),
        ],
      ),
    );
    if (result == true && titleController.text.trim().isNotEmpty) {
      await service.createDeck(titleController.text.trim(), descController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService(uid);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createDeck(context, service),
        icon: const Icon(Icons.add),
        label: const Text('Nova organização'),
      ),
      body: StreamBuilder<List<FlashcardDeck>>(
        stream: service.decksStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: AppColors.black));
          }
          final decks = snapshot.data!;
          if (decks.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'Crie uma organização, por exemplo:\n"Flashcard para estudar"\ne adicione seus flashcards dentro dela.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: decks.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final deck = decks[index];
              return ListTile(
                leading: const Icon(Icons.style_outlined),
                title: Text(deck.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: deck.description.isNotEmpty ? Text(deck.description) : null,
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => service.deleteDeck(deck.id),
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => DeckDetailScreen(uid: uid, deck: deck)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
