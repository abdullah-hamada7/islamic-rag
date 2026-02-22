import "dart:math";

import "document.dart";
import "tokenizer.dart";

class SearchResult {
  SearchResult({required this.chunk, required this.score});

  final DocumentChunk chunk;
  final double score;
}

class LocalIndex {
  final Tokenizer _tokenizer = Tokenizer();
  final Map<String, Map<String, double>> _chunkVectors = {};
  final Map<String, double> _idf = {};
  final Map<String, DocumentChunk> _chunks = {};

  void buildIndex(List<DocumentChunk> chunks) {
    _chunkVectors.clear();
    _idf.clear();
    _chunks.clear();

    if (chunks.isEmpty) {
      return;
    }

    final docFrequency = <String, int>{};
    final termCounts = <String, Map<String, int>>{};

    for (final chunk in chunks) {
      _chunks[chunk.id] = chunk;
      final tokens = _tokenizer.tokenize(chunk.content);
      final counts = <String, int>{};
      for (final token in tokens) {
        counts[token] = (counts[token] ?? 0) + 1;
      }
      termCounts[chunk.id] = counts;
      for (final token in counts.keys) {
        docFrequency[token] = (docFrequency[token] ?? 0) + 1;
      }
    }

    final totalDocs = chunks.length.toDouble();
    for (final entry in docFrequency.entries) {
      _idf[entry.key] = log((totalDocs + 1) / (entry.value + 1)) + 1;
    }

    for (final entry in termCounts.entries) {
      final vector = <String, double>{};
      final totalTerms = entry.value.values.fold<int>(
        0,
        (sum, value) => sum + value,
      );
      for (final termEntry in entry.value.entries) {
        final tf = termEntry.value / max(1, totalTerms);
        final idf = _idf[termEntry.key] ?? 0;
        vector[termEntry.key] = tf * idf;
      }
      _chunkVectors[entry.key] = vector;
    }
  }

  List<SearchResult> search(String query, {int k = 4}) {
    if (_chunkVectors.isEmpty) {
      return [];
    }

    final queryTokens = _tokenizer.tokenize(query);
    if (queryTokens.isEmpty) {
      return [];
    }

    final queryVector = <String, double>{};
    final counts = <String, int>{};
    for (final token in queryTokens) {
      counts[token] = (counts[token] ?? 0) + 1;
    }
    final totalTerms = counts.values.fold<int>(0, (sum, value) => sum + value);
    for (final entry in counts.entries) {
      final tf = entry.value / max(1, totalTerms);
      final idf = _idf[entry.key] ?? 0;
      queryVector[entry.key] = tf * idf;
    }

    final results = <SearchResult>[];
    for (final entry in _chunkVectors.entries) {
      final score = _cosineSimilarity(queryVector, entry.value);
      final chunk = _chunks[entry.key];
      if (chunk != null) {
        results.add(SearchResult(chunk: chunk, score: score));
      }
    }

    results.sort((a, b) => b.score.compareTo(a.score));
    if (results.length > k) {
      return results.sublist(0, k);
    }
    return results;
  }

  double _cosineSimilarity(Map<String, double> a, Map<String, double> b) {
    double dot = 0;
    double normA = 0;
    double normB = 0;

    for (final entry in a.entries) {
      final valueA = entry.value;
      final valueB = b[entry.key] ?? 0;
      dot += valueA * valueB;
      normA += valueA * valueA;
    }

    for (final valueB in b.values) {
      normB += valueB * valueB;
    }

    final denom = sqrt(normA) * sqrt(normB);
    if (denom == 0) {
      return 0;
    }
    return dot / denom;
  }
}
