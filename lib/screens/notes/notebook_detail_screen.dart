import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/notebook.dart';
import '../../models/note_page.dart';
import '../../services/firestore_service.dart';
import 'note_editor_screen.dart';

class NotebookDetailScreen extends StatelessWidget {
  final String uid;
  final Notebook notebook;

  const NotebookDetailScreen({super.key, required this.uid, required this.notebook});

  Future<void> _createPage(BuildContext context, FirestoreService service) async {
    final id = await service.createPage(notebook.id, 'Nova folha');
    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NoteEditorScreen(
            uid: uid,
            notebookId: notebook.id,
            pageId: id,
            initialTitle: 'Nova folha',
            initialContent: '',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService(uid);
    return Scaffold(
      appBar: AppBar(title: Text(notebook.title)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createPage(context, service),
        icon: const Icon(Icons.add),
        label: const Text('Nova folha'),
      ),
      body: StreamBuilder<List<NotePage>>(
        stream: service.pagesStream(notebook.id),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: AppColors.black));
          }
          final pages = snapshot.data!;
          if (pages.isEmpty) {
            return Center(child: Text('Nenhuma folha ainda.', style: Theme.of(context).textTheme.bodyMedium));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: pages.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final page = pages[index];
              return ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(page.title),
                subtitle: Text(
                  page.plainTextPreview.isEmpty ? 'Sem conteúdo' : page.plainTextPreview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NoteEditorScreen(
                      uid: uid,
                      notebookId: notebook.id,
                      pageId: page.id,
                      initialTitle: page.title,
                      initialContent: page.content,
                    ),
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => service.deletePage(notebook.id, page.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
