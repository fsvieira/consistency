import 'package:flutter/material.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:consistency/providers/game_provider.dart';
import 'package:consistency/screens/packs_screen.dart';
import 'package:consistency/screens/pack_screen.dart';
import 'package:consistency/screens/puzzle_screen.dart';
import 'package:consistency/screens/settings_screen.dart';
import 'package:consistency/screens/credits_screen.dart';
import 'package:consistency/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final game = GameProvider();
  await game.init();
  runApp(
    ChangeNotifierProvider.value(
      value: game,
      child: const ConsistencyApp(),
    ),
  );
}

class ConsistencyApp extends StatelessWidget {
  const ConsistencyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, _) => MaterialApp.router(
        title: 'Consistency',
        theme: buildLightTheme(),
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: game.effectiveLocale,
        localeResolutionCallback: resolveAppLocale,
        routerConfig: _router,
      ),
    );
  }
}

/// Maps any Portuguese locale to `pt` and everything else to `en`.
Locale? resolveAppLocale(Locale? locale, Iterable<Locale> supportedLocales) {
  if (locale != null && locale.languageCode == 'pt') {
    return const Locale('pt');
  }
  return const Locale('en');
}

final GoRouter _router = GoRouter(
  initialLocation: '/packs',
  routes: [
    GoRoute(
      path: '/',
      redirect: (context, state) => '/packs',
    ),
    GoRoute(
      path: '/packs',
      pageBuilder: (context, state) =>
          _fadeSlidePage(() => const PacksScreen()),
    ),
    GoRoute(
      path: '/pack/:packIndex',
      pageBuilder: (context, state) {
        final packIndex = int.parse(state.pathParameters['packIndex']!);
        return _fadeSlidePage(() => PackScreen(packIndex: packIndex));
      },
    ),
    GoRoute(
      path: '/puzzle/:packIndex/:gridIndex/:puzzleIndex',
      pageBuilder: (context, state) {
        return _fadeSlidePage(() => PuzzleScreen(
              packIndex: int.parse(state.pathParameters['packIndex']!),
              gridIndex: int.parse(state.pathParameters['gridIndex']!),
              puzzleIndex: int.parse(state.pathParameters['puzzleIndex']!),
            ));
      },
    ),
    GoRoute(
      path: '/settings',
      pageBuilder: (context, state) => _fadeSlidePage(() => const SettingsScreen()),
    ),
    GoRoute(
      path: '/credits',
      pageBuilder: (context, state) => _fadeSlidePage(() => const CreditsScreen()),
    ),
  ],
);

/// Bottom-up slide + fade transition used across all screens.
CustomTransitionPage<void> _fadeSlidePage(Widget Function() builder) =>
    CustomTransitionPage<void>(
      transitionDuration: const Duration(milliseconds: 250),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      child: builder(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );