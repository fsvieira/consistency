import 'package:flutter/material.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:consistency/providers/game_provider.dart';
import 'package:consistency/screens/splash_screen.dart';
import 'package:consistency/screens/packs_screen.dart';
import 'package:consistency/screens/pack_screen.dart';
import 'package:consistency/screens/puzzle_screen.dart';
import 'package:consistency/screens/settings_screen.dart';
import 'package:consistency/screens/credits_screen.dart';
import 'package:consistency/services/audio_service.dart';
import 'package:consistency/services/ads_service.dart';
import 'package:consistency/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final game = GameProvider();
  await game.init();
  AudioService.instance.setSounds(game.settings['sounds'] as bool? ?? true);
  AudioService.instance.setMusic(game.settings['music'] as bool? ?? false);
  await AdsService.instance.init();
  runApp(
    ChangeNotifierProvider.value(
      value: game,
      child: const ConsistencyApp(),
    ),
  );
}

class ConsistencyApp extends StatefulWidget {
  const ConsistencyApp({super.key});

  @override
  State<ConsistencyApp> createState() => _ConsistencyAppState();
}

class _ConsistencyAppState extends State<ConsistencyApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        AudioService.instance.resumeMusic();
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        AudioService.instance.pauseMusic();
    }
  }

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
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      pageBuilder: (context, state) => _fadePage(() => const SplashScreen()),
    ),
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

/// Fade-only transition for the opening splash screen.
CustomTransitionPage<void> _fadePage(Widget Function() builder) =>
    CustomTransitionPage<void>(
      transitionDuration: const Duration(milliseconds: 400),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      child: builder(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          ),
          child: child,
        );
      },
    );