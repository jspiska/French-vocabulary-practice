# French Vocabulary Practice

A SwiftUI app for practicing French vocabulary, grammar, and everyday conversations on iPhone, iPad, and Mac.

## Features

- **Words:** Practice English-to-French or French-to-English vocabulary, organized by category.
- **Sentences:** Complete French sentences with missing words.
- **Irregular verbs:** Study conjugation explanations and examples, listen to forms, then practice with sentences.
- **Situations:** Work through guided French conversations, with English translations for prompts and revealed answers.
- **Speech:** Hear French vocabulary and lesson content, or use speech input to answer exercises.
- **Difficulty plans:** Basic is the free default, with 10 words per category, five sentences, and the Avoir lesson. Beginner ($2.99/month) unlocks full word lists, the beginner sentence set, and Avoir/Être lessons. Advanced ($5.99/month) unlocks all content and includes Beginner.
- **Subscriptions and sign-in:** Subscription IDs and StoreKit code are retained, but subscription checks and purchases are temporarily bypassed. All plans can be selected freely. Apple and Google sign-in buttons are optional; Google needs a real Google iOS OAuth client ID before it can authenticate.
- **Personalized practice:** Basic uses batches of 10. Batches of 20 and 30 remain visible but are disabled on Basic; paid plans can use them. Adjust voice and speech pace in Settings.
- **Launch screen:** A French-themed splash screen appears before the practice interface.

## Requirements

- Xcode 27.2 or newer
- iOS 27.2 or newer for iPhone/iPad, or macOS 27.0.1 or newer for Mac

The app uses SwiftUI and Apple's AVFoundation and Speech frameworks. It has no third-party package dependencies.

## App Store setup

The app bundle identifier is `com.wittysports.frenchvocabtest`. Create these auto-renewable monthly subscription products in App Store Connect and put them in the same subscription group, with Advanced ranked above Beginner:

- `com.wittysports.frenchvocabtest.beginner.monthly` — $2.99/month
- `com.wittysports.frenchvocabtest.advanced.monthly` — $5.99/month

The app's StoreKit implementation uses these product IDs when subscription checks are re-enabled. The current build does not request products, make purchases, restore, or verify entitlements. Sign in with Apple requires the matching App ID capability and provisioning profile. Google sign-in is not operational until a Google iOS OAuth client ID and reversed client ID URL scheme are configured.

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
  CommerceStore.swift               StoreKit products, purchases, and entitlements
  French-Vocabulary-Test.entitlements Sign in with Apple capability
  VocabularyData.swift              Word practice content
  SentenceData.swift                Sentence exercise content
  IrregularVerbData.swift           Irregular-verb lessons and exercises
  SituationData.swift               Guided conversation scenarios
  Assets.xcassets/                  App icon and asset catalog
```
