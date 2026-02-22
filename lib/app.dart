import "package:flutter/material.dart";

import "core/theme.dart";
import "state/chat_controller.dart";
import "ui/chat/chat_page.dart";

class IslamicChatbotApp extends StatefulWidget {
  const IslamicChatbotApp({super.key});

  @override
  State<IslamicChatbotApp> createState() => _IslamicChatbotAppState();
}

class _IslamicChatbotAppState extends State<IslamicChatbotApp> {
  final ChatController _controller = ChatController();
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _controller.initialize();
    if (mounted) {
      setState(() => _ready = true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Islamic Chatbot",
      theme: buildAppTheme(),
      home: Scaffold(
        body: _ready
            ? ChatPage(controller: _controller)
            : const _LoadingScreen(),
      ),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}
