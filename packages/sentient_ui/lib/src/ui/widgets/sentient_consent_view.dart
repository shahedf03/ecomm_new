import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../sentient_ui.dart';

/// A view that presents Sentient UI features and requests necessary permissions.
class SentientConsentView extends StatefulWidget {
  // --- Core Dependencies ---
  final SentientEngine engine;
  final VoidCallback onCompleted;

  // --- UI Configuration ---
  final String title;
  final String description;
  
  // --- Feature Configuration ---
  final Duration captureInterval;
  final bool initialEmotionEnabled;
  final bool initialContextEnabled;
  final bool initialBehaviorEnabled;

  const SentientConsentView({
    Key? key,
    required this.engine,
    required this.onCompleted,
    this.title = 'Enable Sentient Features',
    this.description = 'Choose which features you want to enable to allow the app to adapt to your needs.',
    this.captureInterval = const Duration(seconds: 10),
    this.initialEmotionEnabled = true,
    this.initialContextEnabled = true,
    this.initialBehaviorEnabled = true,
  }) : super(key: key);

  @override
  State<SentientConsentView> createState() => _SentientConsentViewState();
}

class _SentientConsentViewState extends State<SentientConsentView> {
  // --- Internal State ---
  late bool _emotionEnabled;
  late bool _contextEnabled;
  late bool _behaviorEnabled;
  bool _isInitializing = false;

  @override
  void initState() {
    super.initState();
    _emotionEnabled = widget.initialEmotionEnabled;
    _contextEnabled = widget.initialContextEnabled;
    _behaviorEnabled = widget.initialBehaviorEnabled;
  }

  // --- UI Construction ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.description,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.7),
                        ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                children: [
                  _buildFeatureCard(
                    title: 'Emotion Detection',
                    description: 'Uses the front camera to detect facial expressions and adapt the UI accordingly.',
                    permissions: ['Camera'],
                    value: _emotionEnabled,
                    onChanged: (v) => setState(() => _emotionEnabled = v),
                    icon: Icons.face,
                  ),
                  _buildFeatureCard(
                    title: 'Context Awareness',
                    description: 'Adapts to your environment using sensors and noise levels.',
                    permissions: ['Microphone'],
                    value: _contextEnabled,
                    onChanged: (v) => setState(() => _contextEnabled = v),
                    icon: Icons.sensors,
                  ),
                  _buildFeatureCard(
                    title: 'Behavior Tracking',
                    description: 'Learns from your interaction patterns (taps, scroll speed) to improve usability.',
                    permissions: [],
                    value: _behaviorEnabled,
                    onChanged: (v) => setState(() => _behaviorEnabled = v),
                    icon: Icons.touch_app,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isInitializing ? null : _handleContinue,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isInitializing
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Continue'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required String description,
    required List<String> permissions,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    return Card(
      elevation: 0,
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).dividerColor.withOpacity(0.1)),
      ),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).primaryColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Switch(
                  value: value,
                  onChanged: onChanged,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.5,
                    color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.8),
                  ),
            ),
            if (permissions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: permissions.map((perm) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Requires $perm',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // --- Handlers ---
  Future<void> _handleContinue() async {
    setState(() => _isInitializing = true);

    try {
      // 1. Request Permissions based on user selection
      if (_emotionEnabled) {
        final status = await Permission.camera.request();
        if (!status.isGranted) {
           debugPrint('[SentientConsent] Camera permission denied by system.');
        }
      }

      if (_contextEnabled) {
        final status = await Permission.microphone.request();
        if (!status.isGranted) {
          debugPrint('[SentientConsent] Microphone permission denied by system.');
        }
      }

      // 2. Create Config with the passed captureInterval
      final config = SentientConfig(
        enableEmotionDetection: _emotionEnabled,
        enableContextSensing: _contextEnabled,
        enableBehaviorTracking: _behaviorEnabled,
        captureInterval: widget.captureInterval,
      );

      // 3. Initialize Engine using the persistent method
      await widget.engine.saveAndApplyConfig(config);

      // 4. Finish
      if (mounted) {
        widget.onCompleted();
      }
    } catch (e) {
      debugPrint('[SentientConsent] Error initializing: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error initializing Sentient Engine: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isInitializing = false);
      }
    }
  }
}
