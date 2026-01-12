import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../sentient_ui.dart';

/// A wrapper widget that simplifies the integration of Sentient UI.
class SentientApp extends StatefulWidget {
  /// The widget for the default route of the app (Navigator.defaultRouteName, which is /).
  final Widget home;

  /// A one-line description used by the device to identify the app for the user.
  final String? title;

  /// The colors and styles used in the application.
  /// Note: If [enableEmotionTheming] is true, this theme will be overridden by the adaptive emotion theme.
  final ThemeData? theme;

  /// Turns on a little "DEBUG" banner in checked mode to indicate that the app is in debug mode.
  final bool debugShowCheckedModeBanner;

  /// Whether to automatically adapt the app's theme based on detected emotions.
  ///
  /// Defaults to `true`.
  final bool enableEmotionTheming;

  /// The frequency at which the engine samples emotion and context.
  ///
  /// Defaults to 10 seconds.
  final Duration captureInterval;

  /// Initial state for camera-based emotion detection.
  ///
  /// Defaults to `true`. If set to `false`, the consent screen will show this option unchecked by default.
  final bool enableEmotionDetection;

  /// Initial state for microphone/sensor-based context sensing.
  ///
  /// Defaults to `true`. If set to `false`, the consent screen will show this option unchecked by default.
  final bool enableContextSensing;

  /// Initial state for behavior tracking (taps, gestures).
  ///
  /// Defaults to `true`. If set to `false`, the consent screen will show this option unchecked by default.
  final bool enableBehaviorTracking;

  const SentientApp({
    super.key,
    required this.home,
    this.title,
    this.theme,
    this.debugShowCheckedModeBanner = false,
    this.enableEmotionTheming = true,
    this.captureInterval = const Duration(seconds: 10),
    this.enableEmotionDetection = true,
    this.enableContextSensing = true,
    this.enableBehaviorTracking = true,
  });

  @override
  State<SentientApp> createState() => _SentientAppState();
}

class _SentientAppState extends State<SentientApp> {
  late final SentientEngine _engine;
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    _engine = SentientEngine();
    _initializeEngine();
  }

  Future<void> _initializeEngine() async {
    // Attempt to restore configuration (e.g. from SharedPreferences).
    // If successful, the engine becomes initialized.
    await _engine.restoreConfig();
    
    if (mounted) {
      setState(() {
        _isInitializing = false;
      });
    }
  }

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 1. Show loading state while checking persistence
    if (_isInitializing) {
      return MaterialApp(
        debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
        title: widget.title ?? '',
        theme: widget.theme,
        home: const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    // 2. Wrap with Providers and Main App Logic
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _engine),
        ChangeNotifierProvider.value(value: _engine.stateManager),
        ChangeNotifierProvider.value(value: _engine.adaptationManager),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
        title: widget.title ?? '',
        theme: widget.theme,
        // If emotion theming is disabled, we rely on the passed theme (or default).
        // If enabled, the inner logic will override it.
        home: Consumer<SentientEngine>(
          builder: (context, engine, child) {
            // 3. Check Initialization Status
            if (engine.isInitialized) {
              // 4. Wrap home with emotion theming if enabled
              if (widget.enableEmotionTheming) {
                return _buildEmotionThemedHome();
              }
              return widget.home;
            }

            // 5. Show Consent View if not initialized
            return SentientConsentView(
              engine: engine,
              captureInterval: widget.captureInterval,
              initialEmotionEnabled: widget.enableEmotionDetection,
              initialContextEnabled: widget.enableContextSensing,
              initialBehaviorEnabled: widget.enableBehaviorTracking,
              onCompleted: () {
                // The engine is initialized by the view's onCompleted logic (internally calls saveAndApplyConfig).
                // Provider will notify listeners, causing this Consumer to rebuild and show widget.home.
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmotionThemedHome() {
    return Consumer<AdaptationManager>(
      builder: (context, adaptationManager, _) {
        return AnimatedEmotionTheme(
          data: adaptationManager.currentTheme,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          child: Builder(
            builder: (context) {
              final emotionTheme = context.watch<EmotionTheme>();
              return Theme(
                data: emotionTheme.toThemeData(),
                child: widget.home,
              );
            },
          ),
        );
      },
    );
  }
}
