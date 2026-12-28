import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/services/progress_service.dart';
import 'package:consistency/services/puzzle_pack_service.dart';
import 'package:consistency/widgets/game_scaffold.dart';

class PacksScreen extends StatefulWidget {
  const PacksScreen({super.key});

  @override
  State<PacksScreen> createState() => _PacksScreenState();
}

class _PacksScreenState extends State<PacksScreen> {
  Future<List<_PackInfo>> _future = Future.value(const []);

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = _fetch();
  }

  Future<List<_PackInfo>> _fetch() async {
    final service = PuzzlePackService();
    final indexes = service.listPacks();
    return Future.wait(indexes.map((i) async {
      final pack = await service.loadPack(i);
      final pct = await ProgressService.instance
          .packProgress(i, pack.puzzleCount);
      return _PackInfo(index: i, total: pack.puzzleCount, pct: pct);
    }));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GameScaffold(
      appBar: AppBar(
        title: Text(l10n.packsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: l10n.settings,
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: FutureBuilder<List<_PackInfo>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final infos = snapshot.data!;
          return RefreshIndicator(
            onRefresh: () async {
              setState(_load);
              await _future;
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: infos.length,
              itemBuilder: (context, i) => _PackCard(
                info: infos[i],
                onReturn: () async {
                  await context.push('/pack/${infos[i].index}');
                  if (mounted) {
                    setState(_load);
                    await _future;
                  }
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PackInfo {
  final int index;
  final int total;
  final int pct;

  const _PackInfo({required this.index, required this.total, required this.pct});
}

class _PackCard extends StatelessWidget {
  final _PackInfo info;
  final Future<void> Function() onReturn;

  const _PackCard({required this.info, required this.onReturn});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final done = info.pct >= 100;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onReturn,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        scheme.primary,
                        scheme.tertiary,
                      ],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${info.index + 1}',
                    style: TextStyle(
                      color: scheme.onPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.packNumber(info.index + 1),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.puzzlesCount(info.total),
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                _PackProgress(pct: info.pct, done: done),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PackProgress extends StatelessWidget {
  final int pct;
  final bool done;

  const _PackProgress({required this.pct, required this.done});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 44,
          height: 44,
          child: CircularProgressIndicator(
            value: (pct / 100).clamp(0.0, 1.0),
            strokeWidth: 4,
            strokeCap: StrokeCap.round,
            backgroundColor: scheme.surfaceContainerHighest,
            color: done ? const Color(0xFF43B581) : scheme.primary,
          ),
        ),
        Icon(
          done ? Icons.check : Icons.auto_awesome,
          size: done ? 18 : 16,
          color: done ? const Color(0xFF43B581) : scheme.onSurfaceVariant,
        ),
      ],
    );
  }
}