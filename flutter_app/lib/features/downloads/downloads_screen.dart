import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/states.dart';

/// Explains why offline downloads are unavailable and what does work
/// offline. No protected stream is ever saved to the device.
class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Downloads')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const EmptyState(
            icon: Icons.download_for_offline_outlined,
            title: 'Downloads are not available',
            message:
                'This Resonance server streams through short-lived, '
                'authorized links and does not grant offline-storage rights '
                'for any song, so Resonance does not save audio to your '
                'device.',
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Works offline', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  const _Point(
                    icon: Icons.favorite_rounded,
                    text:
                        'Your liked songs, playlists and recent pages are '
                        'cached and shown when you lose connection.',
                  ),
                  const _Point(
                    icon: Icons.image_outlined,
                    text: 'Artwork you have already seen stays on the device.',
                  ),
                  const _Point(
                    icon: Icons.sync_rounded,
                    text:
                        'Playback picks up where it left off once you are '
                        'back online.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            child: TextButton(
              onPressed: () => context.push('/settings'),
              child: const Text('Manage cache in Settings'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
