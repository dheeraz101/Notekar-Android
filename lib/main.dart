import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notekar/l10n/app_localizations.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/screens/note_kar_home.dart';
import 'package:notekar/services/media_storage_service.dart';
import 'package:notekar/theme/app_tokens.dart';
import 'package:notekar/utils/adaptive_engine.dart';
import 'package:notekar/utils/moment_repository.dart';
import 'package:notekar/utils/update_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'services/circuit_breaker_service.dart';
import 'services/device_health_manager.dart';
import 'utils/settings_controller.dart';
import 'utils/settings_provider.dart';

void setupErrorHandling() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('NoteKar Framework Error: ${details.exceptionAsString()}');
  };

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: const Color(0xFF000000),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Color(0xFFFA2D48),
                  size: 44,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Rendering Error Recovered',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  details.exceptionAsString(),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    color: Color(0xFF8E8E93),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  };
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      Workmanager().initialize(callbackDispatcher);
      Workmanager().registerPeriodicTask(
        "midnight-job",
        "midnight_analytics_backup",
        frequency: const Duration(hours: 24),
        constraints: Constraints(requiresBatteryNotLow: true),
      );
      final prefs = await SharedPreferences.getInstance();

      if (task == 'midnight_analytics_backup') {
        // Run daily maintenance and backups
        await MomentRepository().ensureInitialized(preloadedPrefs: prefs);
        await MomentRepository().performDailyMaintenance();
      } else if (task == 'ACTION_LOG_BG') {
        // Enqueue from Android Widget
        // Handle background log
      }
      return true;
    } catch (e) {
      return false;
    }
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupErrorHandling();

  final prefs = await SharedPreferences.getInstance();
  CircuitBreakerService.instance.init(prefs);

  // Initialize critical data and storage before UI mounting to avoid race conditions
  await MomentRepository().ensureInitialized(preloadedPrefs: prefs);
  unawaited(MomentRepository().performDailyMaintenance());
  await MediaStorageService.instance.initialize();

  unawaited(AdaptiveEngine().initialize(prefs: prefs));
  unawaited(DeviceHealthManager.instance.initialize());

  try {
    await Workmanager().initialize(callbackDispatcher);
    await Workmanager().registerPeriodicTask(
      "midnight-job",
      "midnight_analytics_backup",
      frequency: const Duration(hours: 24),
      constraints: Constraints(requiresBatteryNotLow: true),
    );
  } catch (e) {
    debugPrint('Workmanager init ignored or unsupported in test/desktop: $e');
  }

  if (prefs.getBool('auto_delete_update_cache') ?? false) {
    unawaited(UpdateService().clearCachedBuilds());
  }

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
    ),
  );
  final settingsController = SettingsController(prefs);
  runApp(
    SettingsProvider(
      controller: settingsController,
      child: NoteKarApp(prefs: prefs),
    ),
  );
}

class NoteKarApp extends StatefulWidget {
  const NoteKarApp({super.key, this.prefs});

  final SharedPreferences? prefs;

  static NoteKarAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<NoteKarAppState>();

  @override
  State<NoteKarApp> createState() => NoteKarAppState();
}

class NoteKarAppState extends State<NoteKarApp> {
  late String _locale;
  late String _theme;
  late String _accent;
  late bool _highContrast;

  @override
  void initState() {
    super.initState();
    _locale = widget.prefs?.getString('m-locale') ?? 'system';
    _theme =
        widget.prefs?.getString('m-theme') ??
        widget.prefs?.getString('theme') ??
        'dark';
    _accent =
        widget.prefs?.getString('m-accent-color') ??
        widget.prefs?.getString('accent_color') ??
        'blue';
    _highContrast =
        widget.prefs?.getBool('m-high-contrast') ??
        widget.prefs?.getBool('high_contrast') ??
        false;
    final obfuscate = widget.prefs?.getBool('obfuscate_in_recents') ?? false;
    if (obfuscate) {
      const MethodChannel(
        'notekar/files',
      ).invokeMethod<void>('setObfuscateInRecents', {'enabled': true});
    }
  }

  void setLocale(String locale) {
    setState(() {
      _locale = locale;
    });
    widget.prefs?.setString('m-locale', locale);
  }

  void setTheme(String theme) {
    if (_theme != theme) {
      setState(() => _theme = theme);
      widget.prefs?.setString('m-theme', theme);
      widget.prefs?.setString('theme', theme);
    }
  }

  void setAccent(String accent) {
    if (_accent != accent) {
      setState(() => _accent = accent);
      widget.prefs?.setString('m-accent-color', accent);
      widget.prefs?.setString('accent_color', accent);
    }
  }

  void setHighContrast(bool highContrast) {
    if (_highContrast != highContrast) {
      setState(() => _highContrast = highContrast);
      widget.prefs?.setBool('m-high-contrast', highContrast);
      widget.prefs?.setBool('high_contrast', highContrast);
    }
  }

  ThemeData _buildThemeData(String theme, String accent, bool highContrast) {
    final p = paletteFor(theme, accentName: accent, highContrast: highContrast);
    final isLight = !p.isDark;
    final isAmoled = theme == 'amoled';
    final brightness = isLight ? Brightness.light : Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: p.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: p.accent,
        brightness: brightness,
        surface: p.surface2,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface2,
        surfaceTintColor: Colors.transparent,
        shape: NkTokens.radii.squircleCardBorder(
          side: BorderSide(
            color: p.border.withValues(alpha: isAmoled ? 0.8 : 0.4),
          ),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: p.onAccent,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.accent,
          side: BorderSide(color: p.border),
        ),
      ),
      fontFamily: theme == 'matrix' ? 'monospace' : 'Inter',
      textTheme: TextTheme(
        displayLarge: TextStyle(
          color: p.text,
          fontSize: 34,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        headlineLarge: TextStyle(
          color: p.text,
          fontSize: 30,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        headlineMedium: TextStyle(
          color: p.text,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.25,
        ),
        titleLarge: TextStyle(
          color: p.text,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleMedium: TextStyle(
          color: p.text,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.05,
        ),
        bodyLarge: TextStyle(
          color: p.text,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.15,
        ),
        bodyMedium: TextStyle(
          color: p.text,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.2,
        ),
        labelMedium: TextStyle(
          color: p.text2,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.25,
        ),
        labelSmall: TextStyle(
          color: p.text3,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: p.accent,
        scaffoldBackgroundColor: p.bg,
        barBackgroundColor: p.surface2,
        textTheme: CupertinoTextThemeData(
          primaryColor: p.accent,
          textStyle: TextStyle(
            fontFamily: 'Inter',
            color: p.text,
            letterSpacing: -0.2,
            decoration: TextDecoration.none,
          ),
          actionTextStyle: TextStyle(
            fontFamily: 'Inter',
            color: p.accent,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
            decoration: TextDecoration.none,
          ),
          dateTimePickerTextStyle: TextStyle(
            fontFamily: 'Inter',
            color: p.text,
            decoration: TextDecoration.none,
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
          statusBarBrightness: isLight ? Brightness.light : Brightness.dark,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarDividerColor: Colors.transparent,
          systemNavigationBarIconBrightness: isLight
              ? Brightness.dark
              : Brightness.light,
          systemNavigationBarContrastEnforced: false,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      splashFactory: NoSplash.splashFactory,
      extensions: [p],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = paletteFor(
      _theme,
      accentName: _accent,
      highContrast: _highContrast,
    );
    final isLight = !p.isDark;
    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
      statusBarBrightness: isLight ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: isLight
          ? Brightness.dark
          : Brightness.light,
      systemNavigationBarContrastEnforced: false,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: MaterialApp(
        title: 'NoteKar',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: _locale == 'system' ? null : Locale(_locale),
        themeMode: _theme == 'light' ? ThemeMode.light : ThemeMode.dark,
        theme: _buildThemeData(_theme, _accent, _highContrast),
        scrollBehavior: const NoteKarScrollBehavior(),
        builder: (context, child) {
          final media = MediaQuery.of(context);
          final clampedScaler = media.textScaler.clamp(
            minScaleFactor: 0.85,
            maxScaleFactor: 2.0,
          );

          return MediaQuery(
            data: media.copyWith(textScaler: clampedScaler),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: NoteKarHome(preloadedPrefs: widget.prefs),
      ),
    );
  }
}

/// App-wide scroll behavior that applies iOS-style bouncing physics on Android.
class NoteKarScrollBehavior extends MaterialScrollBehavior {
  const NoteKarScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    if (getPlatform(context) == TargetPlatform.android) {
      return const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      );
    }
    return super.getScrollPhysics(context);
  }
}
