import "package:flutter/material.dart";

import "message.dart";

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == ChatRole.user;
    final scheme = Theme.of(context).colorScheme;

    final background = isUser ? scheme.primary : scheme.surface;
    final textColor = isUser ? scheme.onPrimary : scheme.onSurface;
    final align = isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    return Column(
      crossAxisAlignment: align,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: scheme.shadow.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: textColor, height: 1.45),
              ),
              if (message.citations.isNotEmpty && !isUser) ...[
                const SizedBox(height: 10),
                Text(
                  "Sources",
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: textColor.withOpacity(0.7),
                      ),
                ),
                const SizedBox(height: 6),
                for (final citation in message.citations)
                  Text(
                    "• ${citation.source}",
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: textColor.withOpacity(0.75),
                        ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
