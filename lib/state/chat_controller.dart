import "package:flutter/material.dart";

import "../services/answer_generator.dart";
import "../services/rag_service.dart";
import "../ui/chat/message.dart";

class ChatController extends ChangeNotifier {
  ChatController({RagService? service}) : _service = service ?? RagService();

  final RagService _service;
  final List<ChatMessage> _messages = [];
  bool _isThinking = false;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isThinking => _isThinking;

  Map<String, int> get stats => _service.store.stats();

  Future<void> initialize() async {
    await _service.loadBundledPdf("assets/docs/library.pdf");
    notifyListeners();
  }

  Future<void> importDirectory(String path) async {
    await _service.importDirectory(path);
    notifyListeners();
  }

  void addText({required String title, required String content}) {
    _service.addText(title: title, content: content);
    notifyListeners();
  }

  void clearAll() {
    _service.clear();
    _messages.clear();
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }

    _messages.add(ChatMessage.user(trimmed));
    _isThinking = true;
    notifyListeners();

    final ChatAnswer answer = _service.answer(trimmed);
    _messages.add(ChatMessage.bot(answer.text, citations: answer.citations));
    _isThinking = false;
    notifyListeners();
  }
}
