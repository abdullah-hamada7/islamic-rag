import "dart:math";

import "../core/constants.dart";
import "document.dart";

class DocumentParser {
  List<DocumentChunk> chunkDocument(Document doc) {
    final paragraphs = doc.content
        .split(RegExp(r"\n\s*\n"))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();

    if (paragraphs.isEmpty) {
      return [];
    }

    final chunks = <DocumentChunk>[];
    final buffer = StringBuffer();
    var chunkIndex = 0;
    var currentLength = 0;

    for (final paragraph in paragraphs) {
      if (currentLength + paragraph.length > kChunkSize && buffer.isNotEmpty) {
        chunks.add(_buildChunk(doc, chunkIndex, buffer.toString()));
        chunkIndex += 1;
        final overlap = _takeOverlap(buffer.toString(), kChunkOverlap.toInt());
        buffer
          ..clear()
          ..write(overlap);
        currentLength = buffer.length;
      }

      buffer.write(paragraph);
      buffer.write("\n\n");
      currentLength = buffer.length;
    }

    if (buffer.isNotEmpty) {
      chunks.add(_buildChunk(doc, chunkIndex, buffer.toString()));
    }

    return chunks;
  }

  DocumentChunk _buildChunk(Document doc, int index, String content) {
    return DocumentChunk(
      id: "${doc.id}::chunk::$index",
      documentId: doc.id,
      content: content.trim(),
      source: doc.source,
    );
  }

  String _takeOverlap(String text, int overlap) {
    if (text.isEmpty) {
      return "";
    }
    final start = max(0, text.length - overlap);
    return text.substring(start);
  }
}
