import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Consistency'**
  String get appTitle;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @restartPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Restart the puzzle?'**
  String get restartPuzzle;

  /// No description provided for @highlightItem.
  ///
  /// In en, this message translates to:
  /// **'Highlight'**
  String get highlightItem;

  /// No description provided for @clearHighlights.
  ///
  /// In en, this message translates to:
  /// **'Clear highlights'**
  String get clearHighlights;

  /// No description provided for @puzzleTitle.
  ///
  /// In en, this message translates to:
  /// **'Puzzle {n}'**
  String puzzleTitle(Object n);

  /// No description provided for @errorLoadingPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Error loading the puzzle'**
  String get errorLoadingPuzzle;

  /// No description provided for @errorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error: '**
  String get errorPrefix;

  /// No description provided for @victoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Congratulations!'**
  String get victoryTitle;

  /// No description provided for @victoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Puzzle solved!'**
  String get victoryMessage;

  /// No description provided for @continue_.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continue_;

  /// No description provided for @badChoicePlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Bad choice'**
  String get badChoicePlaceTitle;

  /// No description provided for @badChoicePlaceMessage.
  ///
  /// In en, this message translates to:
  /// **'This item does not belong in this cell.'**
  String get badChoicePlaceMessage;

  /// No description provided for @badChoiceEliminateTitle.
  ///
  /// In en, this message translates to:
  /// **'Bad choice'**
  String get badChoiceEliminateTitle;

  /// No description provided for @badChoiceEliminateMessage.
  ///
  /// In en, this message translates to:
  /// **'This is the correct item for this cell. Removing it is a bad choice.'**
  String get badChoiceEliminateMessage;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @sounds.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get sounds;

  /// No description provided for @badChoiceAlert.
  ///
  /// In en, this message translates to:
  /// **'Bad choice alert'**
  String get badChoiceAlert;

  /// No description provided for @badChoiceAlertSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Warn when placing or eliminating a wrong item'**
  String get badChoiceAlertSubtitle;

  /// No description provided for @badChoiceDisableAlert.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show this alert again'**
  String get badChoiceDisableAlert;

  /// No description provided for @badChoiceReenableInSettings.
  ///
  /// In en, this message translates to:
  /// **'You can re-enable it in Settings.'**
  String get badChoiceReenableInSettings;

  /// No description provided for @backgroundMusic.
  ///
  /// In en, this message translates to:
  /// **'Background music'**
  String get backgroundMusic;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follow the device language'**
  String get languageSubtitle;

  /// No description provided for @languageAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get languageAuto;

  /// No description provided for @languagePortugues.
  ///
  /// In en, this message translates to:
  /// **'Português'**
  String get languagePortugues;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @packsTitle.
  ///
  /// In en, this message translates to:
  /// **'Consistency'**
  String get packsTitle;

  /// No description provided for @packTitle.
  ///
  /// In en, this message translates to:
  /// **'Pack'**
  String get packTitle;

  /// No description provided for @packNumber.
  ///
  /// In en, this message translates to:
  /// **'Pack {n}'**
  String packNumber(Object n);

  /// No description provided for @gridSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'{w}×{h} grid'**
  String gridSizeTitle(Object h, Object w);

  /// No description provided for @puzzlesCount.
  ///
  /// In en, this message translates to:
  /// **'{total} puzzles'**
  String puzzlesCount(Object total);

  /// No description provided for @puzzleNumber.
  ///
  /// In en, this message translates to:
  /// **'Puzzle {n}'**
  String puzzleNumber(Object n);

  /// No description provided for @clueListATitle.
  ///
  /// In en, this message translates to:
  /// **'To check'**
  String get clueListATitle;

  /// No description provided for @clueListBTitle.
  ///
  /// In en, this message translates to:
  /// **'Checked'**
  String get clueListBTitle;

  /// No description provided for @clueListAEmpty.
  ///
  /// In en, this message translates to:
  /// **'All clues checked! Move one back if you still need it.'**
  String get clueListAEmpty;

  /// No description provided for @clueListBEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing checked yet. Tap a clue in the other list to move it here.'**
  String get clueListBEmpty;

  /// No description provided for @clueCheckMove.
  ///
  /// In en, this message translates to:
  /// **'Mark as checked'**
  String get clueCheckMove;

  /// No description provided for @clueUncheckMove.
  ///
  /// In en, this message translates to:
  /// **'Move back to To check'**
  String get clueUncheckMove;

  /// No description provided for @clueSelect.
  ///
  /// In en, this message translates to:
  /// **'Select clue'**
  String get clueSelect;

  /// No description provided for @introBoardTitle.
  ///
  /// In en, this message translates to:
  /// **'The goal'**
  String get introBoardTitle;

  /// No description provided for @introBoardMessage.
  ///
  /// In en, this message translates to:
  /// **'Find where each item goes. Each cell holds one item, no repeats. Follow the clues: there is only one solution.'**
  String get introBoardMessage;

  /// No description provided for @introListsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clue lists'**
  String get introListsTitle;

  /// No description provided for @introListsMessage.
  ///
  /// In en, this message translates to:
  /// **'Clues are split between To check and Checked. Tap a clue to move it to the other list.'**
  String get introListsMessage;

  /// No description provided for @introHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get introHelpTitle;

  /// No description provided for @introHelpMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap the ? in the clue bar, then tap a clue to see what it means.'**
  String get introHelpMessage;

  /// No description provided for @helpModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Help mode'**
  String get helpModeTitle;

  /// No description provided for @clueMeaningTitle.
  ///
  /// In en, this message translates to:
  /// **'What does this clue mean?'**
  String get clueMeaningTitle;

  /// No description provided for @clueMeaningHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to see what it means'**
  String get clueMeaningHint;

  /// No description provided for @clueLegendTitle.
  ///
  /// In en, this message translates to:
  /// **'What do the clues mean?'**
  String get clueLegendTitle;

  /// No description provided for @clueLeftOf.
  ///
  /// In en, this message translates to:
  /// **'is immediately to the left of'**
  String get clueLeftOf;

  /// No description provided for @clueNextTo.
  ///
  /// In en, this message translates to:
  /// **'is next to'**
  String get clueNextTo;

  /// No description provided for @clueSamePosition.
  ///
  /// In en, this message translates to:
  /// **'is in the same column as'**
  String get clueSamePosition;

  /// No description provided for @clueMiddle.
  ///
  /// In en, this message translates to:
  /// **'is in one of the middle columns of its group'**
  String get clueMiddle;

  /// No description provided for @placeItem.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get placeItem;

  /// No description provided for @eliminateItem.
  ///
  /// In en, this message translates to:
  /// **'Eliminate'**
  String get eliminateItem;

  /// No description provided for @restoreItem.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreItem;

  /// No description provided for @hiddenItem.
  ///
  /// In en, this message translates to:
  /// **'Hidden item'**
  String get hiddenItem;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get credits;

  /// No description provided for @creditsAuthor.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get creditsAuthor;

  /// No description provided for @creditsGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get creditsGame;

  /// No description provided for @creditsAppIcon.
  ///
  /// In en, this message translates to:
  /// **'App icon'**
  String get creditsAppIcon;

  /// No description provided for @creditsMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get creditsMusic;

  /// No description provided for @creditsSetImages.
  ///
  /// In en, this message translates to:
  /// **'Set images'**
  String get creditsSetImages;

  /// No description provided for @creditsSetImagesNote.
  ///
  /// In en, this message translates to:
  /// **'Generated by Google Gemini'**
  String get creditsSetImagesNote;

  /// No description provided for @creditsSplash.
  ///
  /// In en, this message translates to:
  /// **'Splash screen & design'**
  String get creditsSplash;

  /// No description provided for @creditsLegacy.
  ///
  /// In en, this message translates to:
  /// **'Legacy'**
  String get creditsLegacy;

  /// No description provided for @creditsGameItemGraphics.
  ///
  /// In en, this message translates to:
  /// **'Game item graphics'**
  String get creditsGameItemGraphics;

  /// No description provided for @creditsCandy.
  ///
  /// In en, this message translates to:
  /// **'Game item graphics (Candy)'**
  String get creditsCandy;

  /// No description provided for @creditsOldMusic.
  ///
  /// In en, this message translates to:
  /// **'Old music'**
  String get creditsOldMusic;

  /// No description provided for @creditsLoadingIcon.
  ///
  /// In en, this message translates to:
  /// **'Loading icon'**
  String get creditsLoadingIcon;

  /// No description provided for @creditsNoneItemIcon.
  ///
  /// In en, this message translates to:
  /// **'None item icon'**
  String get creditsNoneItemIcon;

  /// No description provided for @creditsSounds.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get creditsSounds;

  /// No description provided for @creditsSoundClick.
  ///
  /// In en, this message translates to:
  /// **'Sound effects – Click'**
  String get creditsSoundClick;

  /// No description provided for @creditsSoundShowHide.
  ///
  /// In en, this message translates to:
  /// **'Sound effects – Show/Hide item'**
  String get creditsSoundShowHide;

  /// No description provided for @creditsSoundAlerts.
  ///
  /// In en, this message translates to:
  /// **'Sound effects – Alerts'**
  String get creditsSoundAlerts;

  /// No description provided for @creditsSoundFlip.
  ///
  /// In en, this message translates to:
  /// **'Sound effects – Flip'**
  String get creditsSoundFlip;

  /// No description provided for @creditsSoundWin.
  ///
  /// In en, this message translates to:
  /// **'Sound effects – Win'**
  String get creditsSoundWin;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
