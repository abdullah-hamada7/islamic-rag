class Document {
  Document({
    required this.id,
    required this.title,
    required this.content,
    required this.source,
  });

  final String id;
  final String title;
  final String content;
  final String source;
}

class DocumentChunk {
  DocumentChunk({
    required this.id,
    required this.documentId,
    required this.content,
    required this.source,
  });

  final String id;
  final String documentId;
  final String content;
  final String source;
}

class Citation {
  Citation({required this.source, required this.snippet});

  final String source;
  final String snippet;
}
