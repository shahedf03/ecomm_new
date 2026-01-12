import 'package:flutter/foundation.dart';

import 'emotion_state.dart';

/// A data model representing the result of an emotion detection cycle.
@immutable
class EmotionResult {
  final EmotionState dominantEmotion;
  final double confidence;
  final Map<EmotionState, double> probabilities;
  final DateTime timestamp;

  const EmotionResult({
    required this.dominantEmotion,
    required this.confidence,
    required this.probabilities,
    required this.timestamp,
  });

  @override
  String toString() {
    return 'EmotionResult(dominant: $dominantEmotion, confidence: ${confidence.toStringAsFixed(2)}, probabilities: $probabilities, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is EmotionResult &&
        other.dominantEmotion == dominantEmotion &&
        other.confidence == confidence &&
        mapEquals(other.probabilities, probabilities);
  }

  @override
  int get hashCode {
    return dominantEmotion.hashCode ^ confidence.hashCode ^ probabilities.hashCode;
  }
}
