import 'package:flutter/material.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/widgets/game_scaffold.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GameScaffold(
      appBar: AppBar(title: Text(l10n.credits)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _CreditsCard(
            title: l10n.creditsAuthor,
            icon: Icons.person_outline,
            entries: const [
              _Entry('Filipe dos Santos Vieira', 'https://github.com/fsvieira'),
            ],
          ),
          _CreditsCard(
            title: l10n.creditsAppIcon,
            icon: Icons.apps,
            entries: const [
              _Entry('Ravenmore – Fantasy Icon Pack',
                  'https://opengameart.org/content/fantasy-icon-pack-by-ravenmore-0'),
            ],
          ),
          _CreditsCard(
            title: l10n.creditsMusic,
            icon: Icons.music_note,
            entries: const [
              _Entry('Purrple Cat – Bookworm',
                  'https://opengameart.org/content/bookworm'),
            ],
          ),
          _CreditsCard(
            title: l10n.creditsSetImages,
            icon: Icons.image_outlined,
            entries: [
              _Entry(l10n.creditsSetImagesNote, null,
                  subtitle: 'Gemini_Generated_Image_*.jpeg (set_0)'),
            ],
          ),
          _CreditsCard(
            title: l10n.creditsSplash,
            icon: Icons.wallpaper,
            entries: const [
              _Entry('Filipe Vieira', 'https://github.com/fsvieira'),
            ],
          ),
          _CreditsCard(
            title: l10n.creditsLegacy,
            icon: Icons.history,
            entries: [
              _Entry(l10n.creditsGameItemGraphics, 'http://dycha.net',
                  author: 'Ravenmore'),
              _Entry(l10n.creditsCandy,
                  'http://opengameart.org/content/candy-pack-1',
                  author: 'lumimae'),
              _Entry(l10n.creditsLoadingIcon,
                  'http://opengameart.org/content/pixel-art-loading-icon-2',
                  author: 'qubodup'),
              _Entry(l10n.creditsNoneItemIcon,
                  'http://opengameart.org/content/grayscale-icons',
                  author: 'Søren "Shiu" Nielsen'),
              _Entry(l10n.creditsOldMusic, 'http://pixelsphere.org/',
                  author: 'Cynicmusic'),
            ],
          ),
          _CreditsCard(
            title: l10n.creditsSounds,
            icon: Icons.volume_up_outlined,
            entries: [
              _Entry(l10n.creditsSoundClick,
                  'http://opengameart.org/content/menu-selection-click/',
                  author: 'NenadSimic'),
              _Entry(l10n.creditsSoundShowHide,
                  'http://opengameart.org/content/2-metal-weapon-clicks',
                  author: 'Michel Baradari'),
              _Entry(l10n.creditsSoundAlerts,
                  'http://opengameart.org/content/atmospheric-interaction-sound-pack',
                  author: 'legoluft'),
              _Entry(l10n.creditsSoundFlip,
                  'http://opengameart.org/content/key-pickup',
                  author: 'Vinrax'),
              _Entry(l10n.creditsSoundWin,
                  'http://opengameart.org/content/level-up-power-up-coin-get-13-sounds',
                  author: 'wobbleboxx'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Entry {
  final String label;
  final String? url;
  final String? author;
  final String? subtitle;

  const _Entry(this.label, this.url, {this.author, this.subtitle});
}

class _CreditsCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_Entry> entries;

  const _CreditsCard({
    required this.title,
    required this.icon,
    required this.entries,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final entry in entries) _EntryTile(entry: entry),
          ],
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  final _Entry entry;

  const _EntryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final author = entry.author;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (author != null)
            Text(
              '$author – ${entry.label}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            )
          else
            Text(
              entry.label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          if (entry.url != null)
            Text(
              entry.url!,
              style: TextStyle(
                color: scheme.primary,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          if (entry.subtitle != null)
            Text(
              entry.subtitle!,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
        ],
      ),
    );
  }
}