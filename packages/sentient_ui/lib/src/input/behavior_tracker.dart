import 'package:flutter/foundation.dart';
import '../../sentient_ui.dart';
import '../models/behavioral_emotion_result.dart';
import '../models/emotion_state.dart';

// --- Tracker ---

/// Tracks user behavior and maps it to emotions.
class BehaviorTracker {
  BehaviorState _state = BehaviorState.initial();
  
  // Configuration
  static const Duration _window = Duration(milliseconds: 1000);
  static const int _tapThreshold = 2; // 3 taps within 1s -> Frustration/Anger

  /// Registers a tap event.
  /// Updates the internal state based on time window.
  void registerTap() {
    final now = DateTime.now();
    _state = _state.resetIfWindowExpired(_window, now);
    _state = _state.registerTap();
  }

  /// Analyzes the current state for behavioral patterns.
  /// Returns a result if a pattern is detected, otherwise null.
  BehavioralEmotionResult? analyze() {
    // Ensure state is current before analysis
    _state = _state.resetIfWindowExpired(_window, DateTime.now());

    // Logic: If tap count exceeds threshold within the window -> Anger
    if (_state.tapCount >= _tapThreshold) {
      // Basic heuristic: Rapid tapping suggests frustration or anger.
      debugPrint('[BehaviorTracker] Rapid tapping suggests frustration or anger.');
      return const BehavioralEmotionResult(
        detectedEmotion: EmotionState.anger,
        confidence: 0.8,
        reason: 'Rapid tapping detected',
      );
    }
    return null;
  }
}
