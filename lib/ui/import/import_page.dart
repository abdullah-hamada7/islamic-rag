import "package:flutter/material.dart";

import "../../state/chat_controller.dart";

class ImportPage extends StatefulWidget {
  const ImportPage({super.key, required this.controller});

  final ChatController controller;

  @override
  State<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends State<ImportPage> {
  final TextEditingController _pathController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  String _status = "";

  @override
  void dispose() {
    _pathController.dispose();
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Text(
            "Import Library",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            "Add local documents to keep answers grounded and offline.",
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          _SectionCard(
            title: "Import from folder",
            child: Column(
              children: [
                TextField(
                  controller: _pathController,
                  decoration: const InputDecoration(
                    labelText: "Folder path",
                    hintText: "C:\\path\\to\\docs",
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _handleImportFolder,
                    icon: const Icon(Icons.folder_open),
                    label: const Text("Import .txt, .md, .pdf files"),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: "Paste text",
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: "Title",
                    hintText: "Personal Notes on Fiqh",
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _contentController,
                  minLines: 6,
                  maxLines: 12,
                  decoration: const InputDecoration(
                    labelText: "Content",
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _handlePaste,
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text("Add text to library"),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_status.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(_status),
            ),
        ],
      ),
    );
  }

  Future<void> _handleImportFolder() async {
    final path = _pathController.text.trim();
    if (path.isEmpty) {
      setState(() => _status = "Please provide a folder path.");
      return;
    }
    await widget.controller.importDirectory(path);
    setState(() => _status = "Folder import complete.");
  }

  void _handlePaste() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (content.isEmpty) {
      setState(() => _status = "Please paste content before adding.");
      return;
    }
    widget.controller.addText(title: title, content: content);
    _titleController.clear();
    _contentController.clear();
    setState(() => _status = "Text added to library.");
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
