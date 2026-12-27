import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:consistency/providers/game_provider.dart';
import 'package:consistency/services/audio_service.dart';
import 'package:consistency/widgets/game_scaffold.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      appBar: AppBar(title: const Text('Settings')),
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
                    title: const Text(
                      'Sounds',
                      style: TextStyle(fontWeight: FontWeight.w700),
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
                    title: const Text(
                      'Bad choice alert',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text('Warn when placing a wrong item'),
                    value: settings['badchoice'] ?? true,
                    onChanged: (v) => game.setSetting('badchoice', v),
                  ),
                  const Divider(endIndent: 16, indent: 16),
                  SwitchListTile(
                    secondary: const Icon(Icons.music_note),
                    title: const Text(
                      'Background music',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    value: settings['music'] ?? false,
                    onChanged: (v) {
                      game.setSetting('music', v);
                      AudioService.instance.setMusic(v);
                    },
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