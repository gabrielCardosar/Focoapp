import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill/quill_delta.dart' show Delta;
import '../../app_theme.dart';
import '../../services/firestore_service.dart';

class NoteEditorScreen extends StatefulWidget {
  final String uid;
  final String notebookId;
  final String pageId;
  final String initialTitle;
  final String initialContent;

  const NoteEditorScreen({
    super.key,
    required this.uid,
    required this.notebookId,
    required this.pageId,
    required this.initialTitle,
    required this.initialContent,
  });

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _titleController = TextEditingController(text: widget.initialTitle);
  late final QuillController _controller = QuillController(
    document: _loadDocument(widget.initialContent),
    selection: const TextSelection.collapsed(offset: 0),
  );
  late final FirestoreService _service = FirestoreService(widget.uid);
  Timer? _debounce;

  /// Converte o conteúdo salvo (JSON do editor rico) num Document.
  /// Se for uma nota antiga (texto puro, de antes do editor rico existir),
  /// converte esse texto num parágrafo simples, sem perder o conteúdo.
  static Document _loadDocument(String raw) {
    if (raw.trim().isEmpty) return Document();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return Document.fromJson(decoded);
      }
    } catch (_) {
      // não é JSON: nota antiga em texto puro
    }
    final delta = Delta()
      ..insert(raw)
      ..insert('\n');
    return Document.fromDelta(delta);
  }

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  void _onChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), _save);
  }

  Future<void> _save() async {
    final contentJson = jsonEncode(_controller.document.toDelta().toJson());
    await _service.updatePage(
      widget.notebookId,
      widget.pageId,
      title: _titleController.text.trim().isEmpty ? 'Sem título' : _titleController.text.trim(),
      content: contentJson,
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _save();
    _controller.removeListener(_onChanged);
    _controller.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _titleController,
          onChanged: (_) => _onChanged(),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
          decoration: const InputDecoration(border: InputBorder.none, hintText: 'Título da folha'),
        ),
      ),
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.divider)),
            ),
            child: QuillSimpleToolbar(
              controller: _controller,
              config: const QuillSimpleToolbarConfig(),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: QuillEditor.basic(
                controller: _controller,
                config: const QuillEditorConfig(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  placeholder: 'Comece a escrever...',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
