import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/notebook.dart';
import '../../services/firestore_service.dart';
import 'notebook_detail_screen.dart';

class NotebooksScreen extends StatelessWidget {
  final String uid;
  const NotebooksScreen({super.key, required this.uid});

  Future<void> _createNotebook(BuildContext context, FirestoreService service) async {
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Novo caderno'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nome do caderno'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Criar')),
        ],
      ),
    );
    if (title != null && title.isNotEmpty) {
      await service.createNotebook(title);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService(uid);
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _createNotebook(context, service),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Notebook>>(
        stream: service.notebooksStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: AppColors.black));
          }
          final notebooks = snapshot.data!;
          if (notebooks.isEmpty) {
            return Center(
              child: Text(
                'Nenhum caderno ainda.\nToque em + para criar.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(20),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.9,
            ),
            itemCount: notebooks.length,
            itemBuilder: (context, index) {
              final nb = notebooks[index];
              return _NotebookCard(
                notebook: nb,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => NotebookDetailScreen(uid: uid, notebook: nb)),
                ),
                onDelete: () => service.deleteNotebook(nb.id),
              );
            },
          );
        },
      ),
    );
  }
}

class _NotebookCard extends StatelessWidget {
  final Notebook notebook;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _NotebookCard({required this.notebook, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: () => _confirmDelete(context),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.divider),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.black,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
                ),
                child: const Icon(Icons.menu_book_outlined, color: AppColors.white, size: 36),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                notebook.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir caderno?'),
        content: Text('"${notebook.title}" e todas as suas folhas serão excluídos.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              onDelete();
              Navigator.pop(context);
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }
}
