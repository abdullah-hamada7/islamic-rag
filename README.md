# Islamic Chatbot (Offline)

This is a manual Flutter skeleton for a fully offline Islamic chatbot that answers only from a bundled PDF. It includes a simple on-device RAG pipeline (TF-IDF retrieval + extractive answers) and a chat UI.

## What is included
- Offline document ingestion and chunking
- Local TF-IDF vector search (no network calls)
- Extractive answer generator with citations
- Chat UI only (ask questions directly)
- PDF text extraction (offline) via Syncfusion PDF

## Notes
- This is a manual skeleton. It will not run until Flutter is installed.
- The current answer generator is extractive. You can later wire a local LLM (llama.cpp GGUF) behind the `LlmEngine` interface.

## Next steps once Flutter is installed
1. Run `flutter pub get` inside this folder.
2. Start a device or emulator.
3. Run `flutter run`.

## Document ingestion
- Replace `assets/docs/library.pdf` with your Islamic PDF library.
- The app loads and indexes the bundled PDF at startup.
- The app will only answer using retrieved chunks. If nothing relevant is found, it will respond that it lacks information.
