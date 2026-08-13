import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';

class AddFlashcardScreen extends StatefulWidget {
  final String uid;
  final String deckId;

  const AddFlashcardScreen({super.key, required this.uid, required this.deckId});

  @override
  State<AddFlashcardScreen> createState() => _AddFlashcardScreenState();
}

class _AddFlashcardScreenState extends State<AddFlashcardScreen> {
  final _questionController = TextEditingController();
  final _answerController = TextEditingController();
  late final FirestoreService _service = FirestoreService(widget.uid);
  bool _saving = false;

  Future<void> _save({bool addAnother = false}) async {
    if (_questionController.text.trim().isEmpty || _answerController.text.trim().isEmpty) return;
    setState(() => _saving = true);
    await _service.createFlashcard(widget.deckId, _questionController.text.trim(), _answerController.text.trim());
    setState(() => _saving = false);
    if (!mounted) return;
    if (addAnother) {
      _questionController.clear();
      _answerController.clear();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Adicionar flashcard')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _questionController,
              autofocus: true,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Pergunta / Frente do cartão'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _answerController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Resposta / Verso do cartão'),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : () => _save(addAnother: true),
                    child: const Text('Salvar e adicionar outro'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saving ? null : () => _save(),
                    child: const Text('Salvar e voltar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
