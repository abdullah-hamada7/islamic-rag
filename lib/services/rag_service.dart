import "dart:io";

import "package:flutter/services.dart";

import "../core/constants.dart";
import "../data/document.dart";
import "../data/document_store.dart";
import "../data/local_index.dart";
import "answer_generator.dart";
import "pdf_loader.dart";

class RagService {
  RagService({DocumentStore? store, AnswerGenerator? generator})
    : _store = store ?? DocumentStore(),
      _generator = generator ?? ExtractiveAnswerGenerator();

  final DocumentStore _store;
  final AnswerGenerator _generator;
  final PdfLoader _pdfLoader = PdfLoader();
  final LocalIndex _index = LocalIndex();
  bool _indexDirty = true;
  bool _bundledLoaded = false;

  DocumentStore get store => _store;

  void clear() {
    _store.clear();
    _indexDirty = true;
    _bundledLoaded = false;
  }

  void addText({required String title, required String content}) {
    final doc = Document(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim().isEmpty ? "Untitled" : title.trim(),
      content: content,
      source: title.trim().isEmpty ? "Manual entry" : title.trim(),
    );
    _store.addDocument(doc);
    _indexDirty = true;
  }

  Future<int> importDirectory(String path) async {
    final dir = Directory(path);
    if (!await dir.exists()) {
      return 0;
    }

    final files = await dir
        .list(recursive: true)
        .where((entity) => entity is File)
        .cast<File>()
        .toList();

    var imported = 0;
    for (final file in files) {
      final extension = file.path.toLowerCase();
      if (extension.endsWith(".txt") || extension.endsWith(".md")) {
        final content = await file.readAsString();
        addText(title: _filename(file.path), content: content);
        imported += 1;
        continue;
      }
      if (extension.endsWith(".pdf")) {
        final content = await _pdfLoader.extractText(file);
        if (content.trim().isEmpty) {
          continue;
        }
        addText(title: _filename(file.path), content: content);
        imported += 1;
      }
    }
    return imported;
  }

  Future<void> loadBundledPdf(String assetPath) async {
    if (_bundledLoaded) {
      return;
    }
    final data = await rootBundle.load(assetPath);
    final bytes = data.buffer.asUint8List();
    final content = _pdfLoader.extractTextFromBytes(bytes);
    if (content.trim().isNotEmpty) {
      addText(title: _filename(assetPath), content: content);
      _bundledLoaded = true;
    }
  }

  ChatAnswer answer(String query) {
    if (_indexDirty) {
      _index.buildIndex(_store.chunks);
      _indexDirty = false;
    }

    final results = _index.search(query, k: kTopK);

    final filtered = results
        .where((result) => result.score >= kMinScore)
        .toList();
    if (filtered.isEmpty) {
      return ChatAnswer(
        text: "I don't have enough information in the provided documents.",
        citations: const [],
      );
    }
    return _generator.generate(query, filtered);
  }

  String _filename(String path) {
    final parts = path.replaceAll("\\", "/").split("/");
    return parts.isEmpty ? path : parts.last;
  }
}
