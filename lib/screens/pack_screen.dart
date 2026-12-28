import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/services/progress_service.dart';
import 'package:consistency/services/puzzle_pack_service.dart';
import 'package:consistency/widgets/game_scaffold.dart';

class PackScreen extends StatefulWidget {
  final int packIndex;
  const PackScreen({super.key, required this.packIndex});

  @override
  State<PackScreen> createState() => _PackScreenState();
}

class _PackScreenState extends State<PackScreen> {
  late Future<PuzzlePack> _future;
  Map<String, int> _entries = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = _open();
  }

  Future<PuzzlePack> _open() async {
    final service = PuzzlePackService();
    final pack = await service.loadPack(widget.packIndex);
    await _refreshEntries();
    return pack;
  }

  Future<void> _refreshEntries() async {
    final entries = await ProgressService.instance
        .packProgressEntries(widget.packIndex);
    if (mounted) setState(() => _entries = entries);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GameScaffold(
      appBar: AppBar(title: Text(l10n.packTitle)),
      body: FutureBuilder<PuzzlePack>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${l10n.errorPrefix}${snapshot.error}'));
          }
          final pack = snapshot.data!;
          return RefreshIndicator(
            onRefresh: () async {
              setState(_load);
              await _future;
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: pack.grids.length,
              itemBuilder: (context, gi) => _GridTile(
                number: gi + 1,
                grid: pack.grids[gi],
                progressMap: _entries,
                packIndex: widget.packIndex,
                onPuzzleChanged: _refreshEntries,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GridTile extends StatelessWidget {
  final int number;
  final Grid grid;
  final Map<String, int> progressMap;
  final int packIndex;
  final Future<void> Function() onPuzzleChanged;

  const _GridTile({
    required this.number,
    required this.grid,
    required this.progressMap,
    required this.packIndex,
    required this.onPuzzleChanged,
  });

  @override
  Widget build(BuildContext context) {
    final total = grid.puzzles.length;
    final l10n = AppLocalizations.of(context);
    var sum = 0;
    var count = 0;
    progressMap.forEach((key, value) {
      if (key.startsWith('${number - 1}:')) {
        sum += value;
        count++;
      }
    });
    final pct = total == 0 || count == 0 ? 0 : (sum / total).round().clamp(0, 100);
    final done = pct >= 100;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        child: ExpansionTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          collapsedShape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          leading: CircleAvatar(
            backgroundColor: (progressMap.isNotEmpty && pct > 0)
                ? Theme.of(context).colorScheme.primaryContainer
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Text(
              '$number',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          title: Text(
            l10n.gridSizeTitle(grid.w, grid.h),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: Text(
            l10n.puzzlesCount(total),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          trailing: done
              ? const Icon(Icons.check_circle, color: Color(0xFF43B581))
              : _MiniRing(pct: pct),
          childrenPadding: const EdgeInsets.only(bottom: 8),
          children: [
            for (var pi = 0; pi < total; pi++)
              _PuzzleTile(
                number: pi + 1,
                pct: progressMap['${number - 1}:$pi'] ?? 0,
                onTap: () async {
                  await context
                      .push('/puzzle/$packIndex/${number - 1}/$pi');
                  await onPuzzleChanged();
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _MiniRing extends StatelessWidget {
  final int pct;

  const _MiniRing({required this.pct});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 26,
      height: 26,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: (pct / 100).clamp(0.0, 1.0),
            strokeWidth: 3,
            strokeCap: StrokeCap.round,
            backgroundColor: scheme.surfaceContainerHighest,
            color: scheme.primary,
          ),
          Text(
            '$pct',
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PuzzleTile extends StatelessWidget {
  final int number;
  final int pct;
  final VoidCallback onTap;

  const _PuzzleTile({
    required this.number,
    required this.pct,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final done = pct >= 100;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 3, 16, 8),
      child: Material(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: done
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerHighest,
                  child: Text(
                    '$number',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.puzzleNumber(number),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: done ? const Color(0xFF43B581) : scheme.onSurface,
                    ),
                  ),
                ),
                if (done)
                  const Icon(Icons.check_circle, color: Color(0xFF43B581))
                else if (pct > 0)
                  _MiniRing(pct: pct)
                else
                  const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}