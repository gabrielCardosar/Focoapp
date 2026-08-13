import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/flashcard.dart';
import '../../models/flashcard_deck.dart';
import '../../services/firestore_service.dart';

class StudyScreen extends StatefulWidget {
  final String uid;
  final FlashcardDeck deck;

  const StudyScreen({super.key, required this.uid, required this.deck});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  int _index = 0;
  bool _showAnswer = false;

  void _next(int total) {
    setState(() {
      _showAnswer = false;
      _index = (_index + 1) % total;
    });
  }

  void _previous(int total) {
    setState(() {
      _showAnswer = false;
      _index = (_index - 1 + total) % total;
    });
  }

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService(widget.uid);
    return Scaffold(
      appBar: AppBar(title: Text('Estudar: ${widget.deck.title}')),
      body: StreamBuilder<List<Flashcard>>(
        stream: service.flashcardsStream(widget.deck.id),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: AppColors.black));
          }
          final cards = snapshot.data!;
          if (cards.isEmpty) {
            return const Center(child: Text('Adicione flashcards para começar a estudar.'));
          }
          final safeIndex = _index % cards.length;
          final card = cards[safeIndex];
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text('${safeIndex + 1} / ${cards.length}', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 24),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      final isRevealing = !_showAnswer;
                      setState(() => _showAnswer = !_showAnswer);
                      if (isRevealing) {
                        service.logFlashcardReviewed();
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.black, width: 1.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: SingleChildScrollView(
                          child: Text(
                            _showAnswer ? card.answer : card.question,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _showAnswer ? 'Toque para ver a pergunta' : 'Toque no cartão para ver a resposta',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _previous(cards.length),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Anterior'),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _next(cards.length),
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Próximo'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
