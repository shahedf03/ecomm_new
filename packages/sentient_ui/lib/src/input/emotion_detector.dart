import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../../sentient_ui.dart';

class EmotionDetector {
  static const String _modelPath = 'packages/sentient_ui/assets/detect3.tflite';
  static const String _labelsPath = 'packages/sentient_ui/assets/labels.txt';

  late Interpreter _interpreter;
  late List<String> _labels;
  late Map<String, EmotionState> _labelToStateMap;

  Future<void> initialize() async {
    try {
      _interpreter = await Interpreter.fromAsset(_modelPath);
      final labelsData = await rootBundle.loadString(_labelsPath);
      
      _labels = labelsData.split(RegExp(r'[\r\n]+')).where((label) => label.isNotEmpty).toList();
      debugPrint('[EmotionDetector] Labels: $_labels');



      _labelToStateMap = {
        for (var state in EmotionState.values) state.name.toLowerCase(): state,
      };
      debugPrint('[EmotionDetector] Label to State Map: $_labelToStateMap');


      debugPrint('[EmotionDetector] EmotionDetector initialized successfully.');
    } catch (e) {
      throw Exception('[EmotionDetector] Failed to initialize EmotionDetector: $e');
    }
  }

  EmotionResult? detect(img.Image image, {double confidenceThreshold = 0.3}) {
    try {
      final input = _preprocessImage(image);
      final output = _runInference(input);
      return _parseResult(output, confidenceThreshold);
    } catch (e) {
      debugPrint("[EmotionDetector] Error during emotion detection: $e");

      return null;
    }
  }

  List<double> _preprocessImage(img.Image image) {
    final resized = img.copyResize(image, width: 48, height: 48);
    final bytes = resized.getBytes(order: img.ChannelOrder.rgb);
    return bytes.map((e) => e / 255.0).toList();
  }

  List<double> _runInference(List<double> input) {
    final inputTensor = input.reshape([1, 48, 48, 3]);
    final outputTensor = List<double>.filled(_labels.length, 0)
        .reshape([1, _labels.length]);
    _interpreter.run(inputTensor, outputTensor);
    return outputTensor[0];
  }

  /// A simplified, single-pass function to find the dominant emotion and build the probabilities map.
  EmotionResult? _parseResult(List<double> output, double confidenceThreshold) {
    // We will loop through the model's output exactly once to find the winner.
    EmotionState? dominantEmotion;
    double maxConfidence = 0.0;
    final Map<EmotionState, double> probabilities = {};

    // In a single loop, we build the full probability map and find the dominant emotion.
    for (int i = 0; i < output.length; i++) {
      final confidence = output[i];
      final label = _labels[i].trim().toLowerCase();
      final emotionState = _labelToStateMap[label];

      // If the label from the text file matches a known EmotionState, add it to our map.
      if (emotionState != null) {
        probabilities[emotionState] = confidence;
        debugPrint('[EmotionDetector] Emotion: $label, Confidence: $confidence');

        // Check if this is the new highest confidence score.
        if (confidence > maxConfidence) {
          maxConfidence = confidence;
          dominantEmotion = emotionState;
        }
      } else {
        debugPrint('[EmotionDetector] !! LABEL MISMATCH: The label "$label" from labels.txt was not found in the EmotionState enum.');
      }
    }

    // If no emotion had a high enough confidence, or if no labels matched, return nothing.
    if (dominantEmotion == null || maxConfidence < confidenceThreshold) {
      return null;
    }

    debugPrint('[EmotionDetector] Dominant Emotion: $dominantEmotion, Confidence: $maxConfidence');

    // Return the final result with the dominant emotion and the full probability map.
    return EmotionResult(
      dominantEmotion: dominantEmotion,
      confidence: maxConfidence,
      probabilities: probabilities,
      timestamp: DateTime.now(),
    );
  }

  void dispose() {
    _interpreter.close();
  }
}
