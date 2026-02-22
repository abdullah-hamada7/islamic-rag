import "../../data/document.dart";

enum ChatRole { user, bot }

class ChatMessage {
  ChatMessage({
    required this.role,
    required this.text,
    this.citations = const [],
  });

  factory ChatMessage.user(String text) => ChatMessage(
        role: ChatRole.user,
        text: text,
      );

  factory ChatMessage.bot(String text, {List<Citation> citations = const []}) =>
      ChatMessage(
        role: ChatRole.bot,
        text: text,
        citations: citations,
      );

  final ChatRole role;
  final String text;
  final List<Citation> citations;
}
