🌿 Sentient UI

Emotion-Adaptive, Minimalist UI for Flutter

Sentient UI is a Flutter package for building emotion-aware adaptive interfaces that respond intelligently to user emotions, behavior, and context in real time — while preserving clarity, calm, and minimal design.

## Features

🎭 On-device emotion recognition powered by TensorFlow Lite

🎨 Dynamic UI adaptation based on user emotional states

📱 Real-time camera processing with temporal smoothing

💾 Secure local data persistence using HiveDB encryption

🎯 Modular, maintainable architecture following Clean Architecture principles

🌌 Emotion-first design philosophy ensuring calm, readable, and accessible interfaces

## Installation

Add Sentient UI to your `pubspec.yaml` dependencies:

```yaml
dependencies:
  sentient_ui: ^1.0.0
```

Then fetch the package:

```bash
flutter pub get
```

## Usage

Simply wrap your app with `SentientApp`. It handles all initialization, permissions, and state management for you.

```dart
import 'package:flutter/material.dart';
import 'package:sentient_ui/sentient_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SentientApp(
      title: 'Sentient UI App',
      home: const HomeScreen(),
      // Emotion theming is enabled by default
      enableEmotionTheming: true,
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SentientAppBar(
        title: const SentientText("Sentient UI Demo"),
      ),
      body: SafeArea(
        child: Center(
          child: SentientColumn(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: const [
              SentientText(
                  "Sentient Engine is running..."
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

## Emotion-Driven Theming

SentientApp automatically adapts your app's theme based on detected emotional states. This is enabled by default.

### Basic Usage (with emotion theming)
```dart
SentientApp(
  home: HomePage(),
  // Emotion theming enabled by default
)
```

### Disable Emotion Theming
If you prefer static themes:
```dart
SentientApp(
  home: HomePage(),
  enableEmotionTheming: false,
)
```

### How It Works
- The system monitors user interactions and context
- Detects emotional states (calm, energetic, focused, etc.)
- Smoothly transitions themes (500ms animation)
- All children automatically receive the emotion-aware theme

Sentient UI adapts UI colors, tone, and subtle motion to the detected emotion —
without breaking cognitive clarity or visual calm.

## Design Philosophy

> Minimalism is not absence — it is awareness.

Sentient UI is built on the assumption that your app already follows core design principles:

- Apple Human Interface Guidelines (HIG)
- Google Material Design
- Microsoft Fluent Design
- Cognitive psychology & perceptual science (Hick’s Law, Gestalt, Calm Technology)

Sentient UI enhances emotional experience on top of a solid UX foundation, ensuring interfaces remain:

- **Clear and readable**
- **Calm and non-distracting**
- **Accessible and inclusive**

💡 Emotion should breathe through simplicity — not decoration.

## Developer Guidelines

When extending or integrating Sentient UI:

- **Keep visuals minimal** — avoid unnecessary colors, gradients, or motion.
- **Adapt subtly** — emotional changes should be perceptible but not jarring.
- **Maintain accessibility** — ensure readability and contrast.
- **Preserve hierarchy** — keep important elements stable.
- **Prioritize calmness** — adaptive reactions should never overwhelm the user.

## References & Inspiration

Sentient UI draws on research and established design frameworks:

| Domain                 | Reference                                         |
| ---------------------- |---------------------------------------------------|
| Cognitive efficiency   | Hick (1952), Miller (1956), Norman (1988)         |
| Aesthetic usability    | Tractinsky et al. (2000), Tuch et al. (2012)      |
| Visual perception      | Ware (2013), Google UX Study (2012)               |
| Design frameworks      | Apple HIG, Material, Fluent Design                |
| Calm technology        | Weiser (1995), Bakker & Niemantsverdriet (2016)   |

## License

Sentient UI is released under the MIT License.
Contributions are welcome — please respect the core principles of clarity, calm, and emotional balance when submitting code or UI components.
