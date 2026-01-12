import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:permission_handler/permission_handler.dart';
import 'package:sentient_ui/sentient_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sentient_config.dart';

/// The core engine of the Sentient UI framework.
class SentientEngine extends ChangeNotifier {
  // --- Service Dependencies ---
  final EmotionDetector _emotionDetector = EmotionDetector();
  final BehaviorTracker _behaviorTracker = BehaviorTracker();
  final ContextManager _contextManager = ContextManager();
  final StateManager stateManager = StateManager();
  late final AdaptationManager adaptationManager;

  // --- Internal State ---
  CameraController? _cameraController;
  Timer? _captureTimer;
  bool _isInitialized = false;
  bool _isProcessing = false;
  bool _isPaused = false;
  
  // --- Configuration ---
  SentientConfig _config = const SentientConfig();
  final ResolutionPreset _resolution = ResolutionPreset.ultraHigh;
  final double _confidenceThreshold = 0.6;

  // --- Constants ---
  static const String _keyConsented = 'sentient_consented';
  static const String _keyEnableEmotion = 'sentient_enable_emotion';
  static const String _keyEnableContext = 'sentient_enable_context';
  static const String _keyEnableBehavior = 'sentient_enable_behavior';
  static const String _keyCaptureIntervalSeconds = 'sentient_capture_interval_seconds';

  // --- Public Getters ---
  CameraController? get cameraController => _cameraController;
  bool get isCameraReady =>
      _cameraController != null && _cameraController!.value.isInitialized;
  bool get isInitialized => _isInitialized;
  bool get isPaused => _isPaused;
  BehaviorTracker get behaviorTracker => _behaviorTracker;
  ContextManager get contextManager => _contextManager;
  
  /// current configuration of the engine.
  SentientConfig get config => _config;

  SentientEngine() {
    // The AdaptationManager now depends on the StateManager, so we pass it in.
    adaptationManager = AdaptationManager(stateManager);
  }

  /// Attempts to restore configuration from persistent storage.
  ///
  /// Returns `true` if a valid configuration was found and the engine initialized.
  /// Returns `false` if no configuration exists (e.g., first run), indicating
  /// that user consent/configuration is needed.
  Future<bool> restoreConfig() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hasConsented = prefs.getBool(_keyConsented) ?? false;

      if (hasConsented) {
        final intervalSeconds = prefs.getInt(_keyCaptureIntervalSeconds) ?? 10;
        
        final restoredConfig = SentientConfig(
          enableEmotionDetection: prefs.getBool(_keyEnableEmotion) ?? true,
          enableContextSensing: prefs.getBool(_keyEnableContext) ?? true,
          enableBehaviorTracking: prefs.getBool(_keyEnableBehavior) ?? true,
          captureInterval: Duration(seconds: intervalSeconds),
        );
        
        // Initialize with the restored config
        await initialize(config: restoredConfig);
        return true;
      }
    } catch (e) {
      debugPrint('[SentientEngine] Failed to restore config: $e');
    }
    return false;
  }

  /// Saves the given configuration to persistent storage and initializes/updates the engine.
  ///
  /// Call this after the user grants consent or changes settings.
  Future<void> saveAndApplyConfig(SentientConfig config) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyConsented, true);
      await prefs.setBool(_keyEnableEmotion, config.enableEmotionDetection);
      await prefs.setBool(_keyEnableContext, config.enableContextSensing);
      await prefs.setBool(_keyEnableBehavior, config.enableBehaviorTracking);
      await prefs.setInt(_keyCaptureIntervalSeconds, config.captureInterval.inSeconds);
      
      // If not initialized, initialize. If initialized, update.
      if (_isInitialized) {
        updateConfig(config);
      } else {
        await initialize(config: config);
      }
    } catch (e) {
      debugPrint('[SentientEngine] Failed to save config: $e');
      // Still attempt to initialize even if save failed
      if (!_isInitialized) await initialize(config: config);
    }
  }

  /// Initializes the engine and immediately starts the capture loop.
  /// 
  /// Optionally accepts a [SentientConfig] to set initial capabilities.
  Future<void> initialize({SentientConfig? config}) async {
    if (_isInitialized) return;
    
    if (config != null) {
      _config = config;
    }

    try {
      await _emotionDetector.initialize();
      
      // 1. Setup Camera (Emotion Detection) - Only if enabled
      if (_config.enableEmotionDetection) {
        final cameraStatus = await Permission.camera.request();
        
        if (cameraStatus.isGranted) {
          final cameras = await availableCameras();
          if (cameras.isNotEmpty) {
            final frontCamera = cameras.firstWhere(
              (camera) => camera.lensDirection == CameraLensDirection.front,
              orElse: () => cameras.first,
            );

            _cameraController = CameraController(frontCamera, _resolution,
                enableAudio: false, imageFormatGroup: ImageFormatGroup.jpeg);

            await _cameraController!.initialize();
          } else {
            debugPrint('[SentientEngine] No cameras found.');
          }
        } else {
          debugPrint('[SentientEngine] Camera permission denied. Vision features disabled.');
        }
      }

      // 2. Setup Context (Microphone/Sensors) - Only if enabled
      if (_config.enableContextSensing) {
        final micStatus = await Permission.microphone.request();
        if (!micStatus.isGranted) {
          debugPrint('[SentientEngine] Microphone permission denied. Noise context will be unavailable.');
        }
      }

      // We mark initialized as true even if camera failed,
      // so the loop can run for Context and Behavior.
      _isInitialized = true;
      _startPeriodicCapture();

      notifyListeners();
      debugPrint('SentientEngine initialized (Vision: ${_config.enableEmotionDetection && isCameraReady ? "Enabled" : "Disabled"}, Interval: ${_config.captureInterval.inSeconds}s).');

    } catch (e) {
      debugPrint('Failed to initialize SentientEngine: $e');
    }
  }
  
  /// Updates the engine configuration at runtime.
  void updateConfig(SentientConfig newConfig) {
    // Check if interval changed
    final bool intervalChanged = _config.captureInterval != newConfig.captureInterval;
    
    _config = newConfig;
    notifyListeners();
    debugPrint('[SentientEngine] Configuration updated: $_config');
    
    // If interval changed, restart the loop
    if (intervalChanged && _isInitialized) {
      _startPeriodicCapture();
    }
  }

  void _startPeriodicCapture() {
    _captureTimer?.cancel();
    _captureTimer = Timer.periodic(_config.captureInterval, (_) {
      if (!_isProcessing && !_isPaused) {
        _captureAndProcess();
      }
    });
  }

  /// Pauses the automatic emotion detection loop.
  ///
  /// Use this when you want to manually set emotions for testing or debugging.
  void pause() {
    _isPaused = true;
    notifyListeners();
  }

  /// Resumes the automatic emotion detection loop.
  void resume() {
    _isPaused = false;
    notifyListeners();
  }

  Future<void> _captureAndProcess() async {
    _isProcessing = true;
    try {
      // 1. Update Context (Engine-driven sampling)
      if (_config.enableContextSensing) {
         await _contextManager.sampleContext();
      } else {
         // Debug print removed to reduce noise in loops, or keep if critical.
         // debugPrint('[SentientEngine] Context sensing disabled by developer');
      }

      // 2. Behavior-First Analysis
      if (_config.enableBehaviorTracking) {
        final behavioralResult = _behaviorTracker.analyze();
        if (behavioralResult != null) {
          // If a strong behavior is detected, use it and STOP the loop.
          final emotionResult = EmotionResult(
            dominantEmotion: behavioralResult.detectedEmotion,
            confidence: behavioralResult.confidence,
            probabilities: {
              behavioralResult.detectedEmotion: behavioralResult.confidence
            },
            timestamp: DateTime.now(),
          );
          stateManager.updateEmotion(emotionResult);

          // Stop further processing in this cycle.
          return;
        }
      } 

      // 3. Camera-Based Analysis (Vision)
      
      // Check Developer Intent first
      if (!_config.enableEmotionDetection) {
        return;
      }
      
      // Check Battery Constraint (<= 25%)
      // We check the latest context result.
      // final currentContext = _contextManager.currentState.result;
      // if (currentContext.batteryLevel <= 0.25) {
      //   debugPrint('[SentientEngine] Emotion detection skipped (low battery)');
      //   return;
      // }

      // Only proceed if camera is actually available and ready.
      if (isCameraReady) {
        final imageFile = await _cameraController!.takePicture();
        final bytes = await imageFile.readAsBytes();
        final image = await compute(img.decodeImage, bytes);

        if (image != null) {
          final rawResult = _emotionDetector.detect(image,
              confidenceThreshold: _confidenceThreshold);

          if (rawResult != null) {
            stateManager.updateEmotion(rawResult);
          }
        }
      }
    } catch (e) {
      debugPrint('Error during capture and process: $e');
    } finally {
      _isProcessing = false;
    }
  }

  @override
  Future<void> dispose() async {
    _captureTimer?.cancel();
    await _cameraController?.dispose();
    _emotionDetector.dispose();
    adaptationManager.dispose();
    _contextManager.dispose();
    _isInitialized = false;
    super.dispose();
    debugPrint('SentientEngine disposed.');
  }
}
