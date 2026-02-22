import "../data/document.dart";
import "../data/local_index.dart";
import "../data/tokenizer.dart";

class ChatAnswer {
  ChatAnswer({required this.text, required this.citations});

  final String text;
  final List<Citation> citations;
}

abstract class AnswerGenerator {
  ChatAnswer generate(String query, List<SearchResult> results);
}

class ExtractiveAnswerGenerator implements AnswerGenerator {
  final Tokenizer _tokenizer = Tokenizer();

  @override
  ChatAnswer generate(String query, List<SearchResult> results) {
    if (results.isEmpty) {
      return ChatAnswer(
        text: "I don't have enough information in the provided documents.",
        citations: const [],
      );
    }

    final keywords = _tokenizer.tokenize(query).toSet();
    final selectedChunks = results.take(2).toList();
    final sentences = <String>[];

    for (final result in selectedChunks) {
      final chunkSentences = result.chunk.content
          .split(RegExp(r"(?<=[.!?])\s+"))
          .map((sentence) => sentence.trim())
          .where((sentence) => sentence.isNotEmpty)
          .toList();

      for (final sentence in chunkSentences) {
        final tokens = _tokenizer.tokenize(sentence).toSet();
        if (tokens.intersection(keywords).isNotEmpty) {
          sentences.add(sentence);
        }
      }
    }

    final answerText = sentences.isEmpty
        ? selectedChunks.map((result) => result.chunk.content).join("\n\n")
        : sentences.join(" ");

    final citations = selectedChunks
        .map(
          (result) => Citation(
            source: result.chunk.source,
            snippet: _snippet(result.chunk.content),
          ),
        )
        .toList();

    return ChatAnswer(text: answerText.trim(), citations: citations);
  }

  String _snippet(String content) {
    final normalized = content.replaceAll(RegExp(r"\s+"), " ").trim();
    if (normalized.length <= 180) {
      return normalized;
    }
    return "${normalized.substring(0, 180)}...";
  }
}
