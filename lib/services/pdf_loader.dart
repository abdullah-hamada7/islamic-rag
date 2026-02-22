import "dart:io";
import "dart:typed_data";

import "package:syncfusion_flutter_pdf/pdf.dart";

class PdfLoader {
  Future<String> extractText(File file) async {
    final bytes = await file.readAsBytes();
    return extractTextFromBytes(bytes);
  }

  String extractTextFromBytes(Uint8List bytes) {
    final document = PdfDocument(inputBytes: bytes);
    final extractor = PdfTextExtractor(document);
    final text = extractor.extractText();
    document.dispose();
    return text;
  }
}
