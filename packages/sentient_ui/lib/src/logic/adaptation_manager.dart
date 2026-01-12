import 'package:flutter/material.dart';
import 'package:sentient_ui/sentient_ui.dart';

import '../models/emotion_state.dart';
import '../input/context_manager.dart';

/// Manages the application's UI adaptations in response to emotional state changes.
///
/// This class acts as a bridge between the [StateManager] (which holds the user's
/// current emotion) and the UI. It listens for emotion changes and uses a
/// rule-based system to select an appropriate [EmotionTheme] to apply.
///
/// This is a [ChangeNotifier], allowing widgets to subscribe to theme changes.
class AdaptationManager extends ChangeNotifier {
  final StateManager _stateManager;
  final ContextManager _contextManager = ContextManager(); // Singleton instance
  
  // Use the context-aware rule engine
  final RuleEngine ruleEngine = RuleEngine.contextAware();

  // The current theme, initialized to the theme for the 'neutral' state.
  EmotionTheme _currentTheme = EmotionTheme.neutral();

  /// The active [EmotionTheme] that the UI should be using.
  EmotionTheme get currentTheme => _currentTheme;

  AdaptationManager(this._stateManager) {
    // Start listening to the StateManager as soon as this manager is created.
    _stateManager.addListener(_onStateChanged);
    
    // Also listen to context changes (e.g., Night Mode, Battery)
    _contextManager.addListener(_onStateChanged);

    // Initialize the theme based on the current emotion and context.
    _updateTheme();
  }

  /// The listener that is called whenever the emotional state OR context changes.
  void _onStateChanged() {
    _updateTheme();
  }

  void _updateTheme() {
    final emotionResult = _stateManager.currentEmotion;
    final contextResult = _contextManager.currentState.result;

    final adaptation = ruleEngine.evaluate(emotionResult, contextResult);

    // Only update and notify if the theme actually changed.
    if (_currentTheme != adaptation.theme) {
      _currentTheme = adaptation.theme;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    // Clean up by removing the listeners when the manager is disposed.
    _stateManager.removeListener(_onStateChanged);
    _contextManager.removeListener(_onStateChanged);
    super.dispose();
  }
}
