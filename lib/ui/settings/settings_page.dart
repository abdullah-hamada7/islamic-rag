import "package:flutter/material.dart";

import "../../state/chat_controller.dart";

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.controller});

  final ChatController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final stats = controller.stats;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              Text(
                "Settings",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                "Your library stays on-device.",
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 18),
              _StatTile(
                title: "Documents",
                value: stats["documents"]?.toString() ?? "0",
              ),
              _StatTile(
                title: "Chunks",
                value: stats["chunks"]?.toString() ?? "0",
              ),
              const SizedBox(height: 18),
              FilledButton.tonalIcon(
                onPressed: () => _confirmClear(context),
                icon: const Icon(Icons.delete_outline),
                label: const Text("Clear library and chat"),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Clear everything?"),
        content: const Text(
          "This removes all imported documents and chat history from this device.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Clear"),
          ),
        ],
      ),
    );

    if (result == true) {
      controller.clearAll();
    }
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: scheme.primary),
          ),
        ],
      ),
    );
  }
}
