import "document.dart";
import "document_parser.dart";

class DocumentStore {
  final List<Document> _documents = [];
  final List<DocumentChunk> _chunks = [];
  final DocumentParser _parser = DocumentParser();

  List<Document> get documents => List.unmodifiable(_documents);
  List<DocumentChunk> get chunks => List.unmodifiable(_chunks);

  void clear() {
    _documents.clear();
    _chunks.clear();
  }

  void addDocument(Document document) {
    _documents.add(document);
    _chunks.addAll(_parser.chunkDocument(document));
  }

  Map<String, int> stats() {
    return {
      "documents": _documents.length,
      "chunks": _chunks.length,
    };
  }
}
