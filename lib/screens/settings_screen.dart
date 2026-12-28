import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/providers/game_provider.dart';
import 'package:consistency/services/audio_service.dart';
import 'package:consistency/widgets/game_scaffold.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GameScaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: Consumer<GameProvider>(
        builder: (context, game, child) {
          final settings = game.settings;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SettingsCard(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.volume_up),
                    title: Text(
                      l10n.sounds,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    value: settings['sounds'] ?? true,
                    onChanged: (v) {
                      game.setSetting('sounds', v);
                      AudioService.instance.setSounds(v);
                    },
                  ),
                  const Divider(endIndent: 16, indent: 16),
                  SwitchListTile(
                    secondary: const Icon(Icons.lightbulb_outline),
                    title: Text(
                      l10n.badChoiceAlert,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(l10n.badChoiceAlertSubtitle),
                    value: settings['badchoice'] ?? true,
                    onChanged: (v) => game.setSetting('badchoice', v),
                  ),
                  const Divider(endIndent: 16, indent: 16),
                  SwitchListTile(
                    secondary: const Icon(Icons.music_note),
                    title: Text(
                      l10n.backgroundMusic,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    value: settings['music'] ?? false,
                    onChanged: (v) {
                      game.setSetting('music', v);
                      AudioService.instance.setMusic(v);
                    },
                  ),
                  const Divider(endIndent: 16, indent: 16),
                  _LanguagePicker(language: game.language),
                  const Divider(endIndent: 16, indent: 16),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(
                      l10n.credits,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/credits'),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LanguagePicker extends StatelessWidget {
  final String language;

  const _LanguagePicker({required this.language});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final game = context.read<GameProvider>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.language),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  l10n.language,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'auto',
                label: Text(l10n.languageAuto),
              ),
              ButtonSegment(value: 'pt', label: const Text('PT')),
              ButtonSegment(value: 'en', label: const Text('EN')),
            ],
            selected: {language},
            onSelectionChanged: (values) => game.setLanguage(values.first),
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              visualDensity: VisualDensity.compact,
            ),
          ),
          if (language == 'auto') ...[
            const SizedBox(height: 8),
            Text(
              l10n.languageSubtitle,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(children: children),
      ),
    );
  }
}