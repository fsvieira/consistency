// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Consistency';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get restart => 'Restart';

  @override
  String get restartPuzzle => 'Restart the puzzle?';

  @override
  String get tryMode => 'Try mode';

  @override
  String puzzleTitle(Object n) {
    return 'Puzzle $n';
  }

  @override
  String get errorLoadingPuzzle => 'Error loading the puzzle';

  @override
  String get errorPrefix => 'Error: ';

  @override
  String get victoryTitle => 'Congratulations!';

  @override
  String get victoryMessage => 'Puzzle solved!';

  @override
  String get continue_ => 'Continue';

  @override
  String get badChoicePlaceTitle => 'Bad choice';

  @override
  String get badChoicePlaceMessage => 'This item does not belong in this cell.';

  @override
  String get badChoiceEliminateTitle => 'Bad choice';

  @override
  String get badChoiceEliminateMessage =>
      'This is the correct item for this cell. Removing it is a bad choice.';

  @override
  String get settings => 'Settings';

  @override
  String get sounds => 'Sounds';

  @override
  String get badChoiceAlert => 'Bad choice alert';

  @override
  String get badChoiceAlertSubtitle =>
      'Warn when placing or eliminating a wrong item';

  @override
  String get badChoiceDisableAlert => 'Don\'t show this alert again';

  @override
  String get badChoiceReenableInSettings => 'You can re-enable it in Settings.';

  @override
  String get backgroundMusic => 'Background music';

  @override
  String get language => 'Language';

  @override
  String get languageSubtitle => 'Follow the device language';

  @override
  String get languageAuto => 'Auto';

  @override
  String get languagePortugues => 'Português';

  @override
  String get languageEnglish => 'English';

  @override
  String get packsTitle => 'Consistency';

  @override
  String get packTitle => 'Pack';

  @override
  String packNumber(Object n) {
    return 'Pack $n';
  }

  @override
  String gridSizeTitle(Object h, Object w) {
    return '$w×$h grid';
  }

  @override
  String puzzlesCount(Object total) {
    return '$total puzzles';
  }

  @override
  String puzzleNumber(Object n) {
    return 'Puzzle $n';
  }

  @override
  String clueMoveTo(Object target) {
    return 'Move to $target';
  }

  @override
  String get clueSelect => 'Select clue';

  @override
  String get clueNoCluesHere => 'No clues here';

  @override
  String get placeItem => 'Place';

  @override
  String get eliminateItem => 'Eliminate';

  @override
  String get restoreItem => 'Restore';

  @override
  String get hiddenItem => 'Hidden item';
}
