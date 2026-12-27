import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:consistency/models/puzzle_data.dart';

/// Loads puzzle packs from `assets/puzzles/pack_N.json`.
class PuzzlePackService {
  static const int packCount = 7;

  /// Returns the list of available pack indexes.
  List<int> listPacks() => List.generate(packCount, (i) => i);

  /// Loads and decodes a pack by index. Throws if the asset is missing or
  /// malformed.
  Future<PuzzlePack> loadPack(int index) async {
    if (index < 0 || index >= packCount) {
      throw ArgumentError.value(index, 'index', 'pack index out of range');
    }
    final jsonString = await rootBundle.loadString('assets/puzzles/pack_$index.json');
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    return PuzzlePack.fromJson(decoded);
  }
}
