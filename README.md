# French Vocabulary Practice

A SwiftUI app for practicing French vocabulary, grammar, and everyday conversations on iPhone, iPad, and Mac.

## Features

- **Words:** Practice English-to-French or French-to-English vocabulary, organized by category.
- **Sentences:** Complete French sentences with missing words.
- **Irregular verbs:** Study conjugation explanations and examples, listen to forms, then practice with sentences.
- **Situations:** Work through guided French conversations, with English translations for prompts and revealed answers.
- **Speech:** Hear French vocabulary and lesson content, or use speech input to answer exercises.
- **Personalized practice:** Choose Simple or Difficult sentence practice, batches of 10, 20, or 30 items, and adjust voice and speech pace in Settings. Simple sentences practice avoir and être with easier vocabulary; word lists and situations are unchanged.
- **Launch screen:** A French-themed splash screen appears before the practice interface.

## Requirements

- Xcode 27.2 or newer
- iOS 27.2 or newer for iPhone/iPad, or macOS 27.0.1 or newer for Mac

The app uses SwiftUI and Apple's AVFoundation and Speech frameworks. It has no third-party package dependencies.

## Open and run

1. Clone this repository.
2. Open `French-Vocabulary-Test.xcodeproj` in Xcode.
3. Select the `French-Vocabulary-Test` scheme and an iPhone, iPad, or Mac destination.
4. Build and run.

You can also build from Terminal:

```sh
# iOS Simulator
xcodebuild \
  -project French-Vocabulary-Test.xcodeproj \
  -scheme French-Vocabulary-Test \
  -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  build

# macOS
xcodebuild \
  -project French-Vocabulary-Test.xcodeproj \
  -scheme French-Vocabulary-Test \
  -destination 'platform=macOS' \
  build
```

Speech input requires microphone and speech-recognition permission. The app asks for permission when you use that feature.

## Project layout

```text
French-Vocabulary-Test.xcodeproj/   Xcode project
French-Vocabulary-Test/
  MyApp.swift                       App entry point and launch screen
  ContentView.swift                 Practice modes, settings, and shared UI
  VocabularyData.swift              Word practice content
  SentenceData.swift                Sentence exercise content
  IrregularVerbData.swift           Irregular-verb lessons and exercises
  SituationData.swift               Guided conversation scenarios
  Assets.xcassets/                  App icon and asset catalog
```
