/// Configuration for the Sentient Engine.
///
/// Allows developers to explicitly enable or disable capabilities
/// at runtime or initialization time.
class SentientConfig {
  /// Whether camera-based emotion detection is enabled.
  ///
  /// If false, the engine will not access the camera or run the emotion detector.
  final bool enableEmotionDetection;

  /// Whether context sensing (sensors, noise, battery, etc.) is enabled.
  ///
  /// If false, the engine will not sample the environment.
  final bool enableContextSensing;

  /// Whether user behavior tracking (gestures, interaction patterns) is enabled.
  ///
  /// If false, the engine will not analyze user behavior.
  final bool enableBehaviorTracking;

  /// The frequency at which the engine samples emotion and context.
  ///
  /// Defaults to 10 seconds.
  final Duration captureInterval;

  const SentientConfig({
    this.enableEmotionDetection = true,
    this.enableContextSensing = true,
    this.enableBehaviorTracking = true,
    this.captureInterval = const Duration(seconds: 10),
  });

  /// Creates a copy of this config with the given fields replaced with new values.
  SentientConfig copyWith({
    bool? enableEmotionDetection,
    bool? enableContextSensing,
    bool? enableBehaviorTracking,
    Duration? captureInterval,
  }) {
    return SentientConfig(
      enableEmotionDetection:
          enableEmotionDetection ?? this.enableEmotionDetection,
      enableContextSensing: enableContextSensing ?? this.enableContextSensing,
      enableBehaviorTracking:
          enableBehaviorTracking ?? this.enableBehaviorTracking,
      captureInterval: captureInterval ?? this.captureInterval,
    );
  }

  @override
  String toString() =>
      'SentientConfig(emotion: $enableEmotionDetection, context: $enableContextSensing, behavior: $enableBehaviorTracking, interval: ${captureInterval.inSeconds}s)';
}
