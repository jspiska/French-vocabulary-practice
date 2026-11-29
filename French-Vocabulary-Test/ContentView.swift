import AVFoundation
import AuthenticationServices
import Combine
import Speech
import StoreKit
import SwiftUI
#if os(iOS)
import UIKit
#endif

struct ContentView: View {
    @AppStorage("vocabulary.word-set") private var savedWordSet = "v"
    @AppStorage("vocabulary.auto-speak") private var autoSpeak = true
    @AppStorage("vocabulary.batch-size") private var batchSize = 10
    @AppStorage("learning.level") private var savedLearningLevel = LearningLevel.basic.rawValue
    @AppStorage("account.authenticated-provider") private var authenticatedProvider = ""
    @AppStorage("account.apple-user-id") private var appleUserID = ""
    @AppStorage("learner.name") private var learnerName = ""
    @AppStorage("speech.voice") private var savedVoice = FrenchVoice.woman.rawValue
    @AppStorage("speech.pace") private var savedPace = SpeechPace.intermediate.rawValue
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    @FocusState private var focusedInput: InputField?
    @StateObject private var speaker = FrenchSpeaker()
    @StateObject private var speechInput = SpeechInput()
    @StateObject private var commerceStore = CommerceStore()
    @State private var pendingPaidLevel: LearningLevel?
    @State private var presentedAlert: PresentedAlert?
    @State private var paidSheetMessage: String?

    @State private var wordSet: WordSet = .verbs
    @State private var direction: Direction = .englishToFrench
    @State private var fullOrder: [VocabWord] = []
    @State private var deck: [VocabWord] = []
    @State private var groupIndex = 0
    @State private var index = 0
    @State private var correctCount = 0
    @State private var missed: [VocabWord] = []
    @State private var answer = ""
    @State private var feedback: Feedback?
    @State private var didCheckAnswer = false
    @State private var didFinish = false
    @State private var isReview = false
    @State private var practiceTab: PracticeTab = .words
    @State private var sentenceFullOrder: [SentenceExercise] = []
    @State private var sentenceDeck: [SentenceExercise] = []
    @State private var sentenceGroupIndex = 0
    @State private var sentenceIndex = 0
    @State private var sentenceCorrectCount = 0
    @State private var sentenceMissed: [SentenceExercise] = []
    @State private var sentenceAnswer = ""
    @State private var sentenceFeedback: Feedback?
    @State private var sentenceDidCheckAnswer = false
    @State private var sentenceDidFinish = false
    @State private var sentenceIsReview = false
    @State private var selectedSituation: SituationScenario?
    @State private var situationStepIndex = 0
    @State private var situationPromptIndex = 0
    @State private var situationCorrectCount = 0
    @State private var situationMissed: [SituationPrompt] = []
    @State private var situationAnswer = ""
    @State private var situationFeedback: Feedback?
    @State private var situationDidCheckAnswer = false
    @State private var situationDidFinish = false
    @State private var selectedIrregularVerb: IrregularVerbLesson?
    @State private var irregularPhase: IrregularVerbPhase = .explanation
    @State private var irregularDeck: [IrregularVerbExercise] = []
    @State private var irregularIndex = 0
    @State private var irregularAnswer = ""
    @State private var irregularFeedback: Feedback?
    @State private var irregularDidCheckAnswer = false
    @State private var irregularDidFinish = false
    @State private var irregularCorrectCount = 0
    @State private var irregularMissed: [IrregularVerbExercise] = []
    private var groupSize: Int {
        guard learningLevel != .basic else { return 10 }
        return [10, 20, 30].contains(batchSize) ? batchSize : 10
    }
    private var learningLevel: LearningLevel {
        let savedLevel = LearningLevel(savedValue: savedLearningLevel) ?? .basic
        guard savedLevel.isPaid else { return .basic }
        return commerceStore.isEntitlementReady && hasAccess(to: savedLevel) ? savedLevel : .basic
    }
    private var sentenceExercises: [SentenceExercise] {
        switch learningLevel {
        case .basic:
            Array(SentenceData.simple.prefix(5))
        case .beginner:
            SentenceData.simple
        case .advanced:
            SentenceData.all
        }
    }
    private var irregularVerbLessons: [IrregularVerbLesson] {
        switch learningLevel {
        case .basic:
            IrregularVerbData.all.filter { $0.id == "avoir" }
        case .beginner:
            IrregularVerbData.all.filter { $0.id == "avoir" || $0.id == "etre" }
        case .advanced:
            IrregularVerbData.all
        }
    }
    private var palette: Palette { Palette(isDark: colorScheme == .dark) }
    private var selectedVoice: FrenchVoice { FrenchVoice(rawValue: savedVoice) ?? .woman }
    private var selectedPace: SpeechPace { SpeechPace(rawValue: savedPace) ?? .intermediate }
    private var trimmedLearnerName: String { learnerName.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var groupCount: Int { max(1, (fullOrder.count + groupSize - 1) / groupSize) }
    private var currentWord: VocabWord? {
        deck.indices.contains(index) ? deck[index] : nil
    }
    private var currentSentence: SentenceExercise? {
        sentenceDeck.indices.contains(sentenceIndex) ? sentenceDeck[sentenceIndex] : nil
    }
    private var currentSituationStep: SituationStep? {
        guard let selectedSituation, selectedSituation.steps.indices.contains(situationStepIndex) else { return nil }
        return selectedSituation.steps[situationStepIndex]
    }
    private var currentSituationPrompt: SituationPrompt? {
        guard let currentSituationStep, currentSituationStep.prompts.indices.contains(situationPromptIndex) else { return nil }
        return currentSituationStep.prompts[situationPromptIndex]
    }

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    titleBar

                    switch practiceTab {
                    case .words:
                        wordsPractice
                    case .sentences:
                        sentencesPractice
                    case .irregular:
                        irregularVerbsPractice
                    case .situations:
                        situationsPractice
                    case .settings:
                        settingsPractice
                    }
                }
                .frame(maxWidth: 560, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 28)
                .padding(.bottom, 48)
                .frame(maxWidth: .infinity)
            }
            .background(palette.background.ignoresSafeArea())
            .onTapGesture {
                focusedInput = nil
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                practiceTabs
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 8)
                    .background(palette.background.opacity(0.96))
            }

        }
        .onAppear {
            focusedInput = nil
            verifySavedAppleSignIn()
            selectSet(WordSet(rawValue: savedWordSet) ?? .verbs)
            if sentenceFullOrder.isEmpty {
                startSentenceGroup(0)
            }
            Task { @MainActor in
                await Task.yield()
                focusedInput = nil
                dismissKeyboard()
            }
        }
        .onDisappear {
            speechInput.cancel()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                speechInput.cancel()
            } else {
                Task { await commerceStore.refreshEntitlements() }
            }
        }
        .onChange(of: savedLearningLevel) { _, _ in
            refreshPracticeForLearningLevel()
        }
        .onChange(of: commerceStore.activeProductIDs) { _, _ in
            normalizeSavedLearningLevel()
            refreshPracticeForLearningLevel()
        }
        .onChange(of: commerceStore.isEntitlementReady) { _, isReady in
            if isReady {
                normalizeSavedLearningLevel()
                refreshPracticeForLearningLevel()
            }
        }
        .task {
            await commerceStore.loadProducts()
            await commerceStore.refreshEntitlements()
        }
        .task {
            await commerceStore.observeTransactions()
        }
        .sheet(item: $pendingPaidLevel) { level in
            paidTierSheet(level)
        }
        .onChange(of: commerceStore.errorMessage) { _, message in
            if let message, pendingPaidLevel == nil {
                presentedAlert = PresentedAlert(title: "Purchase", message: message)
            }
        }
        .alert(item: $presentedAlert) { alert in
            Alert(
                title: Text(alert.title),
                message: Text(alert.message),
                dismissButton: .default(Text("OK")) {
                    if alert.title == "Purchase" {
                        commerceStore.errorMessage = nil
                    }
                }
            )
        }
    }

    private var practiceTabs: some View {
        HStack(spacing: 6) {
            ForEach(PracticeTab.allCases) { tab in
                Button {
                    practiceTab = tab
                    focusedInput = nil
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 17, weight: .semibold))
                        Text(tab.title)
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(practiceTab == tab ? palette.accent : palette.muted)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background {
                        if practiceTab == tab {
                            RoundedRectangle(cornerRadius: 14)
                                .fill(palette.accent.opacity(colorScheme == .dark ? 0.2 : 0.1))
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(practiceTab == tab ? .isSelected : [])
            }
        }
        .padding(6)
        .background(palette.card)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(palette.line, lineWidth: 1))
        .shadow(color: .black.opacity(colorScheme == .dark ? 0 : 0.06), radius: 12, y: 3)
    }

    private var titleBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "character.book.closed.fill")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(palette.accentInk)
                .frame(width: 44, height: 44)
                .background(palette.accent)
                .clipShape(RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 3) {
                Text("FRENCH VOCABULARY")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(1.1)
                    .foregroundStyle(palette.muted)
                Text(titleProgressMessage)
                    .font(.system(size: 21, weight: .semibold, design: .serif))
                    .foregroundStyle(palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(titleProgressDetail)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(palette.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Spacer(minLength: 0)

            Image(systemName: "sparkles")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(palette.accent)
                .padding(10)
                .background(palette.accent.opacity(colorScheme == .dark ? 0.16 : 0.08))
                .clipShape(Circle())
                .accessibilityHidden(true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(palette.card)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(palette.line, lineWidth: 1))
    }

    private var titleProgressMessage: String {
        let feedback: Feedback?
        let isFinished: Bool
        let hasProgress: Bool

        switch practiceTab {
        case .words:
            feedback = didCheckAnswer ? self.feedback : nil
            isFinished = didFinish
            hasProgress = correctCount + missed.count > 0
        case .sentences:
            feedback = sentenceDidCheckAnswer ? sentenceFeedback : nil
            isFinished = sentenceDidFinish
            hasProgress = sentenceCorrectCount + sentenceMissed.count > 0
        case .irregular:
            feedback = irregularDidCheckAnswer ? irregularFeedback : nil
            isFinished = irregularDidFinish
            hasProgress = irregularCorrectCount + irregularMissed.count > 0
        case .situations:
            feedback = situationDidCheckAnswer ? situationFeedback : nil
            isFinished = selectedSituation != nil && situationDidFinish
            hasProgress = situationCorrectCount + situationMissed.count > 0
        case .settings:
            feedback = nil
            isFinished = false
            hasProgress = false
        }

        if isFinished {
            return learnerGreeting("Félicitations")
        }
        if let feedback {
            switch feedback.tone {
            case .correct:
                return learnerGreeting("Bravo")
            case .accent:
                return learnerGreeting("Bien joué")
            case .incorrect:
                return learnerGreeting("Courage")
            }
        }
        if hasProgress {
            return learnerGreeting("On continue")
        }
        return learnerGreeting("Bonjour")
    }

    private var titleProgressDetail: String {
        switch practiceTab {
        case .words:
            guard !deck.isEmpty else { return "Choose a word set to begin" }
            return "\(progressLabel) · \(correctCount) correct"
        case .sentences:
            guard !sentenceDeck.isEmpty else { return "Preparing sentences" }
            let current = min(sentenceIndex + 1, sentenceDeck.count)
            return "Sentences · \(current)/\(sentenceDeck.count) · \(sentenceCorrectCount) correct"
        case .irregular:
            guard let selectedIrregularVerb else { return "Choose an irregular verb" }
            let current = irregularDidFinish ? irregularDeck.count : min(irregularIndex + 1, irregularDeck.count)
            if irregularPhase == .explanation { return "\(selectedIrregularVerb.infinitive) · explanation" }
            return "\(selectedIrregularVerb.infinitive) · \(current)/\(max(irregularDeck.count, 1)) · \(irregularCorrectCount) correct"
        case .situations:
            guard let selectedSituation else { return "Choose a situation to begin" }
            let answered = selectedSituation.steps.prefix(situationStepIndex)
                .reduce(0) { $0 + $1.prompts.count } + situationPromptIndex
            let current = situationDidFinish ? selectedSituation.promptCount : min(answered + 1, selectedSituation.promptCount)
            return "\(current)/\(selectedSituation.promptCount) replies · \(situationCorrectCount) correct"
        case .settings:
            return "Your practice progress will appear here"
        }
    }

    private func learnerGreeting(_ greeting: String) -> String {
        trimmedLearnerName.isEmpty ? "\(greeting) !" : "\(greeting), \(trimmedLearnerName) !"
    }

    private var settingsPractice: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 5) {
                Text("Your settings")
                    .font(.system(size: 26, weight: .semibold, design: .serif))
                    .foregroundStyle(palette.ink)
                Text("Personalize your practice and French voice.")
                    .font(.system(size: 14))
                    .foregroundStyle(palette.muted)
            }

            VStack(alignment: .leading, spacing: 9) {
                settingLabel("YOUR NAME", icon: "person")
                TextField("Enter your name", text: $learnerName)
                    .font(.system(size: 17))
                    .foregroundStyle(palette.ink)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 13)
                    .background(palette.background)
                    .clipShape(RoundedRectangle(cornerRadius: 11))
                    .overlay(RoundedRectangle(cornerRadius: 11).stroke(palette.line, lineWidth: 1))
#if os(iOS)
                    .textContentType(.givenName)
                    .textInputAutocapitalization(.words)
#endif
                    .focused($focusedInput, equals: .name)
                    .autocorrectionDisabled()
            }
            .settingsCard(palette)

            VStack(alignment: .leading, spacing: 12) {
                settingLabel("PLAN & DIFFICULTY", icon: "slider.horizontal.3")
                Text("Basic is free and limited to 10 words per category, 5 sentences, and Avoir. Beginner and Advanced unlock more practice with monthly subscriptions.")
                    .font(.system(size: 12))
                    .foregroundStyle(palette.muted)
                HStack(spacing: 10) {
                    ForEach(LearningLevel.allCases) { level in
                        preferenceOption(
                            title: level.title,
                            subtitle: levelSubtitle(level),
                            icon: level.icon,
                            selected: learningLevel == level
                        ) {
                            selectLearningLevel(level)
                        }
                    }
                }
            }
            .settingsCard(palette)

            VStack(alignment: .leading, spacing: 12) {
                settingLabel("ACCOUNT & PURCHASES", icon: "person.crop.circle")
                Text(authenticatedProvider.isEmpty
                     ? "Sign in with Apple to choose a paid plan. Google login is waiting for provider setup; App Store subscriptions control access."
                     : "Signed in with \(authenticatedProvider). Subscription access is verified by the App Store.")
                    .font(.system(size: 12))
                    .foregroundStyle(palette.muted)
                Button {
                    Task { await commerceStore.restorePurchases() }
                } label: {
                    Label("Restore purchases", systemImage: "arrow.clockwise")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(palette.accent)
                }
                .buttonStyle(.plain)
                Link(destination: URL(string: "https://apps.apple.com/account/subscriptions")!) {
                    Label("Manage subscriptions", systemImage: "arrow.up.right.square")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(palette.accent)
                }
            }
            .settingsCard(palette)

            VStack(alignment: .leading, spacing: 12) {
                settingLabel("BATCH SIZE", icon: "rectangle.grid.1x2")
                Text("Choose how many words or sentences appear in each practice batch. Larger batches are available with a paid plan.")
                    .font(.system(size: 12))
                    .foregroundStyle(palette.muted)
                HStack(spacing: 10) {
                    ForEach([10, 20, 30], id: \.self) { size in
                        preferenceOption(
                            title: "\(size)",
                            subtitle: learningLevel == .basic && size > 10 ? "Beginner+" : "per batch",
                            icon: "number",
                            selected: groupSize == size,
                            isDisabled: learningLevel == .basic && size > 10
                        ) {
                            setBatchSize(size)
                        }
                    }
                }
            }
            .settingsCard(palette)

            VStack(alignment: .leading, spacing: 12) {
                settingLabel("FRENCH SPEAKER", icon: "waveform")
                HStack(spacing: 10) {
                    preferenceOption(
                        title: "Woman",
                        subtitle: "Female voice",
                        icon: "person.fill",
                        selected: selectedVoice == .woman
                    ) {
                        savedVoice = FrenchVoice.woman.rawValue
                    }
                    preferenceOption(
                        title: "Man",
                        subtitle: "Male voice",
                        icon: "person.fill",
                        selected: selectedVoice == .man
                    ) {
                        savedVoice = FrenchVoice.man.rawValue
                    }
                }
            }
            .settingsCard(palette)

            VStack(alignment: .leading, spacing: 12) {
                settingLabel("SPEAKING SPEED", icon: "speedometer")
                VStack(spacing: 8) {
                    ForEach(SpeechPace.allCases) { pace in
                        paceOption(pace)
                    }
                }
            }
            .settingsCard(palette)

            HStack(spacing: 12) {
                Button {
                    let greeting = trimmedLearnerName.isEmpty ? "Bonjour !" : "Bonjour, \(trimmedLearnerName) !"
                    speakFrench(greeting)
                } label: {
                    Label("Preview voice", systemImage: "play.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(palette.accentInk)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(palette.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)

                Button {
                    autoSpeak.toggle()
                } label: {
                    Label(
                        autoSpeak ? "Auto-play on" : "Auto-play off",
                        systemImage: autoSpeak ? "speaker.wave.2.fill" : "speaker.slash"
                    )
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(palette.accent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(palette.card)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func levelSubtitle(_ level: LearningLevel) -> String {
        guard let product = commerceStore.products[level.productID] else {
            return level == .basic ? "Free · limited practice" : level.listPrice
        }
        return "\(product.displayPrice) / month"
    }

    private func hasAccess(to level: LearningLevel) -> Bool {
        switch level {
        case .basic:
            true
        case .beginner:
            commerceStore.activeProductIDs.contains(SubscriptionProduct.beginner)
                || commerceStore.activeProductIDs.contains(SubscriptionProduct.advanced)
        case .advanced:
            commerceStore.activeProductIDs.contains(SubscriptionProduct.advanced)
        }
    }

    private func selectLearningLevel(_ level: LearningLevel) {
        guard level.isPaid else {
            savedLearningLevel = level.rawValue
            return
        }
        if hasAccess(to: level) {
            savedLearningLevel = level.rawValue
        } else {
            paidSheetMessage = nil
            pendingPaidLevel = level
        }
    }

    private func paidTierSheet(_ level: LearningLevel) -> some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("\(level.title) subscription")
                    .font(.system(size: 25, weight: .semibold, design: .serif))
                    .foregroundStyle(palette.ink)
                Text(level.purchaseDescription)
                    .font(.system(size: 14))
                    .foregroundStyle(palette.muted)

                if authenticatedProvider.isEmpty {
                    SignInWithAppleButton(.signIn) { request in
                        request.requestedScopes = [.email, .fullName]
                    } onCompletion: { result in
                        switch result {
                        case .success(let authorization):
                            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
                                  credential.identityToken != nil else {
                                paidSheetMessage = "Apple sign-in completed without a valid identity token."
                                return
                            }
                            authenticatedProvider = "Apple"
                            appleUserID = credential.user
                            paidSheetMessage = nil
                        case .failure(let error):
                            if (error as? ASAuthorizationError)?.code != .canceled {
                                paidSheetMessage = error.localizedDescription
                            }
                        }
                    }
                    .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
                    .frame(height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                    Button {
                        paidSheetMessage = "Add a Google iOS OAuth client ID and its reversed client ID URL scheme to enable Google login."
                    } label: {
                        Label("Google sign-in (not configured)", systemImage: "globe")
                            .font(.system(size: 15, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(palette.card)
                            .foregroundStyle(palette.ink)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.line, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    Text("Google login needs a real OAuth client ID; the current value is a placeholder.")
                        .font(.system(size: 12))
                        .foregroundStyle(palette.muted)
                } else {
                    Label("Signed in with \(authenticatedProvider)", systemImage: "checkmark.circle.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(palette.good)

                    if hasAccess(to: level) {
                        Button("Continue with \(level.title)") {
                            savedLearningLevel = level.rawValue
                            pendingPaidLevel = nil
                        }
                        .buttonStyle(.borderedProminent)
                    } else if let product = commerceStore.products[level.productID] {
                        Button {
                            Task {
                                if await commerceStore.purchase(productID: level.productID) {
                                    savedLearningLevel = level.rawValue
                                    pendingPaidLevel = nil
                                }
                            }
                        } label: {
                            Text("Subscribe · \(product.displayPrice) / month")
                                .font(.system(size: 15, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                        }
                        .buttonStyle(.borderedProminent)
                    } else {
                        Text("This subscription isn't available yet. Configure the product in App Store Connect.")
                            .font(.system(size: 13))
                            .foregroundStyle(palette.bad)
                    }
                    Text("Subscriptions renew monthly. Sign-in is stored on this device; subscription access is verified by the App Store.")
                        .font(.system(size: 12))
                        .foregroundStyle(palette.muted)
                }

                if let paidSheetMessage {
                    Text(paidSheetMessage)
                        .font(.system(size: 12))
                        .foregroundStyle(palette.bad)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let purchaseError = commerceStore.errorMessage {
                    Text(purchaseError)
                        .font(.system(size: 12))
                        .foregroundStyle(palette.bad)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)
            }
            .padding(22)
            .frame(maxWidth: 480, maxHeight: .infinity, alignment: .topLeading)
            .background(palette.background)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { pendingPaidLevel = nil }
                }
            }
        }
        .frame(minWidth: 320, minHeight: 360)
    }

    private func refreshPracticeForLearningLevel() {
        if learningLevel == .basic && batchSize != 10 {
            batchSize = 10
        }
        fullOrder = words(for: wordSet).shuffled()
        groupIndex = 0
        startGroup(0)
        sentenceFullOrder = sentenceExercises.shuffled()
        sentenceGroupIndex = 0
        startSentenceGroup(0)
        if let selectedIrregularVerb,
           !irregularVerbLessons.contains(where: { $0.id == selectedIrregularVerb.id }) {
            self.selectedIrregularVerb = nil
        }
    }

    private func normalizeSavedLearningLevel() {
        guard commerceStore.isEntitlementReady,
              let savedLevel = LearningLevel(savedValue: savedLearningLevel),
              savedLevel.isPaid,
              !hasAccess(to: savedLevel) else { return }
        savedLearningLevel = LearningLevel.basic.rawValue
    }

    private func verifySavedAppleSignIn() {
        guard authenticatedProvider == "Apple", !appleUserID.isEmpty else { return }
        ASAuthorizationAppleIDProvider().getCredentialState(forUserID: appleUserID) { state, error in
            Task { @MainActor in
                if let error {
                    authenticatedProvider = ""
                    appleUserID = ""
                    presentedAlert = PresentedAlert(
                        title: "Sign-In Status",
                        message: "Apple sign-in status couldn't be checked: \(error.localizedDescription)"
                    )
                } else if state != .authorized {
                    authenticatedProvider = ""
                    appleUserID = ""
                }
            }
        }
    }

    private func settingLabel(_ title: String, icon: String) -> some View {
        Label(title, systemImage: icon)
            .font(.system(size: 11, weight: .semibold, design: .monospaced))
            .tracking(0.7)
            .foregroundStyle(palette.muted)
    }

    private func preferenceOption(
        title: String,
        subtitle: String,
        icon: String,
        selected: Bool,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .semibold))
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(selected ? palette.accent : palette.muted)
            }
            .foregroundStyle(isDisabled ? palette.muted : (selected ? palette.accent : palette.ink))
            .frame(maxWidth: .infinity, minHeight: 92, alignment: .leading)
            .padding(.horizontal, 13)
            .background(selected ? palette.accent.opacity(colorScheme == .dark ? 0.18 : 0.08) : palette.background)
            .clipShape(RoundedRectangle(cornerRadius: 13))
            .overlay {
                RoundedRectangle(cornerRadius: 13)
                    .stroke(selected ? palette.accent : palette.line, lineWidth: selected ? 1.5 : 1)
            }
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func paceOption(_ pace: SpeechPace) -> some View {
        let isSelected = selectedPace == pace
        return Button {
            savedPace = pace.rawValue
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                    .font(.system(size: 18))
                    .foregroundStyle(isSelected ? palette.accent : palette.muted)
                VStack(alignment: .leading, spacing: 2) {
                    Text(pace.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(palette.ink)
                    Text(pace.description)
                        .font(.system(size: 12))
                        .foregroundStyle(palette.muted)
                }
                Spacer()
                Text(pace.speedLabel)
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(isSelected ? palette.accent : palette.muted)
            }
            .padding(11)
            .background(isSelected ? palette.accent.opacity(colorScheme == .dark ? 0.14 : 0.06) : palette.background)
            .clipShape(RoundedRectangle(cornerRadius: 11))
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(isSelected ? palette.accent : palette.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var wordsPractice: some View {
        VStack(alignment: .leading, spacing: 18) {
            header
            progress
            card
            Text("Missing accents are accepted but flagged. Nouns need their article (le, la, l' or les). Words come in groups of \(groupSize). Press Enter to check, Enter again for the next word. Hold the microphone to speak instead of typing. Tap the speaker to hear the French.")
                .font(.system(size: 13))
                .foregroundStyle(palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var sentencesPractice: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Les phrases")
                .font(.system(size: 26, weight: .semibold, design: .serif))
                .foregroundStyle(palette.ink)

            sentenceProgress
            sentenceCard

            Text("Translate the English sentence into French. Add the missing word or words, or hold the microphone to speak. Sentences come in groups of \(groupSize).")
                .font(.system(size: 13))
                .foregroundStyle(palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var sentenceProgress: some View {
        let count = max(1, (sentenceFullOrder.count + groupSize - 1) / groupSize)
        return VStack(spacing: 5) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(palette.line)
                    Capsule()
                        .fill(palette.accent)
                        .frame(width: geometry.size.width * sentenceProgressFraction)
                }
            }
            .frame(height: 6)

            HStack {
                Text("\(sentenceIsReview ? "Review of " : "")Group \(sentenceGroupIndex + 1) of \(count) · \(min(sentenceIndex + 1, sentenceDeck.count)) / \(sentenceDeck.count)")
                Spacer()
                Text("\(sentenceCorrectCount) correct")
            }
            .font(.system(size: 12, weight: .regular, design: .monospaced))
            .foregroundStyle(palette.muted)
        }
    }

    private var sentenceProgressFraction: CGFloat {
        guard !sentenceDeck.isEmpty else { return 0 }
        return sentenceDidFinish ? 1 : CGFloat(sentenceIndex) / CGFloat(sentenceDeck.count)
    }

    @ViewBuilder
    private var sentenceCard: some View {
        if sentenceDidFinish {
            sentenceCompletionCard
        } else if let exercise = currentSentence {
            sentenceQuestionCard(exercise)
        } else {
            VStack(spacing: 12) {
                ProgressView()
                Text("Preparing sentences…")
                    .foregroundStyle(palette.muted)
            }
            .frame(maxWidth: .infinity, minHeight: 180)
            .cardSurface(palette)
        }
    }

    private func sentenceQuestionCard(_ exercise: SentenceExercise) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Translate into French")
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .tracking(1)
                .textCase(.uppercase)
                .foregroundStyle(palette.muted)

            Text(exercise.prompt)
                .font(.system(size: 24, weight: .medium, design: .serif))
                .foregroundStyle(palette.ink)
                .fixedSize(horizontal: false, vertical: true)

            Text([exercise.prefix, "________", exercise.suffix].filter { !$0.isEmpty }.joined(separator: " "))
                .font(.system(size: 17))
                .foregroundStyle(palette.muted)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                TextField("Missing word or words", text: $sentenceAnswer)
                    .font(.system(size: 18))
                    .foregroundStyle(palette.ink)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(palette.background)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.line, lineWidth: 1.5))
#if os(iOS)
                    .textInputAutocapitalization(.never)
#endif
                    .autocorrectionDisabled()
                    .submitLabel(.go)
                    .focused($focusedInput, equals: .sentence)
                    .disabled(sentenceDidCheckAnswer)
                    .onSubmit(submitSentenceAnswer)

                microphoneControl(localeIdentifier: "fr-FR", answer: $sentenceAnswer)
                    .disabled(sentenceDidCheckAnswer)

                Button(sentenceDidCheckAnswer ? "Next" : "Check") {
                    submitSentenceAnswer()
                }
                .disabled(speechInput.isRecording || speechInput.isRequestingAccess || speechInput.isFinalizing)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(palette.accentInk)
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(palette.accent)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .buttonStyle(.plain)
            }

            speechStatus

            HStack(spacing: 6) {
                ForEach(["é", "è", "ê", "â", "ç", "à", "ô"], id: \.self) { accent in
                    Button(accent) {
                        sentenceAnswer.append(accent)
                        focusInput(.sentence)
                    }
                    .font(.system(size: 16))
                    .foregroundStyle(palette.ink)
                    .frame(width: 38, height: 34)
                    .background(palette.card)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.line, lineWidth: 1))
                    .buttonStyle(.plain)
                }
            }

            if let sentenceFeedback {
                VStack(alignment: .leading, spacing: 5) {
                    Text(sentenceFeedback.heading)
                        .font(.system(size: 16, weight: .bold))

                    HStack(spacing: 8) {
                        speakerButton(for: exercise.french)
                        Text(exercise.french)
                            .font(.system(size: 16))
                            .foregroundStyle(palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(sentenceFeedback.tone.background(in: palette))
                .foregroundStyle(sentenceFeedback.tone.foreground(in: palette))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            HStack {
                Button("I don't know, show me") {
                    if !sentenceDidCheckAnswer { checkSentenceAnswer(rawAnswer: "") }
                }
                Spacer()
                Button("Restart this group") {
                    startSentenceGroup(sentenceGroupIndex)
                }
            }
            .font(.system(size: 13))
            .foregroundStyle(palette.accent)
            .buttonStyle(.plain)
            .underline()
        }
        .cardSurface(palette)
    }

    private var sentenceCompletionCard: some View {
        let total = max(sentenceDeck.count, 1)
        let percent = Int((Double(sentenceCorrectCount) / Double(total) * 100).rounded())
        let verdict = percent >= 90 ? "Excellent" : percent >= 70 ? "Good work" : percent >= 50 ? "Getting there" : "Worth another go"
        let groupCount = max(1, (sentenceFullOrder.count + groupSize - 1) / groupSize)
        let isLastGroup = sentenceGroupIndex >= groupCount - 1

        return VStack(spacing: 14) {
            Text(sentenceIsReview ? "Review of group \(sentenceGroupIndex + 1) complete" : "Group \(sentenceGroupIndex + 1) of \(groupCount) complete")
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundStyle(palette.muted)

            Text("\(sentenceCorrectCount) / \(sentenceDeck.count)")
                .font(.system(size: 48, weight: .semibold, design: .serif))
                .foregroundStyle(palette.ink)

            Text("\(verdict) · \(percent)% · \(sentenceMissed.isEmpty ? "nothing missed" : "\(sentenceMissed.count) missed")")
                .foregroundStyle(palette.muted)

            VStack(spacing: 8) {
                if isLastGroup {
                    completionButton("Start again with a new shuffle", prominent: true) {
                        sentenceFullOrder = sentenceExercises.shuffled()
                        sentenceGroupIndex = 0
                        startSentenceGroup(0)
                    }
                } else {
                    completionButton("Next \(min(groupSize, sentenceFullOrder.count - (sentenceGroupIndex + 1) * groupSize)) →", prominent: true) {
                        startSentenceGroup(sentenceGroupIndex + 1)
                    }
                }

                completionButton("Repeat these \(min(groupSize, sentenceFullOrder.count - sentenceGroupIndex * groupSize))", prominent: false) {
                    startSentenceGroup(sentenceGroupIndex)
                }

                if !sentenceMissed.isEmpty {
                    completionButton("Practice the \(sentenceMissed.count) I missed", prominent: false) {
                        sentenceIsReview = true
                        runSentences(sentenceMissed)
                    }
                }
            }

            if !sentenceMissed.isEmpty {
                VStack(spacing: 6) {
                    ForEach(sentenceMissed) { exercise in
                        HStack(alignment: .top, spacing: 10) {
                            Text(exercise.prompt)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            HStack(spacing: 5) {
                                speakerButton(for: exercise.french, small: true)
                                Text(exercise.french)
                                    .fontWeight(.bold)
                                    .multilineTextAlignment(.trailing)
                            }
                            .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                        .font(.system(size: 13))
                        .foregroundStyle(palette.ink)
                    }
                }
                .padding(.top, 12)
                .overlay(alignment: .top) {
                    Rectangle().fill(palette.line).frame(height: 1)
                }
            }
        }
        .multilineTextAlignment(.center)
        .cardSurface(palette)
    }

    @ViewBuilder
    private var irregularVerbsPractice: some View {
        if let lesson = selectedIrregularVerb {
            irregularVerbWalkthrough(lesson)
        } else {
            irregularVerbPicker
        }
    }

    private var irregularVerbPicker: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Choose an irregular verb")
                .font(.system(size: 26, weight: .semibold, design: .serif))
                .foregroundStyle(palette.ink)

            Text("Learn the conjugation, listen to example sentences, then take a five-sentence test.")
                .font(.system(size: 14))
                .foregroundStyle(palette.muted)

            ForEach(irregularVerbLessons) { lesson in
                Button {
                    startIrregularVerb(lesson)
                } label: {
                    HStack(spacing: 16) {
                        Image(systemName: lesson.icon)
                            .font(.system(size: 24, weight: .medium))
                            .foregroundStyle(palette.accent)
                            .frame(width: 58, height: 58)
                            .background(palette.background)
                            .clipShape(RoundedRectangle(cornerRadius: 14))

                        VStack(alignment: .leading, spacing: 4) {
                            Text(lesson.infinitive)
                                .font(.system(size: 20, weight: .semibold, design: .serif))
                                .foregroundStyle(palette.ink)
                            Text(lesson.english)
                                .font(.system(size: 13))
                                .foregroundStyle(palette.muted)
                        }

                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(palette.muted)
                    }
                    .padding(16)
                    .background(palette.card)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(lesson.infinitive), \(lesson.english)")
            }
        }
    }

    private func irregularVerbWalkthrough(_ lesson: IrregularVerbLesson) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            Button {
                selectedIrregularVerb = nil
                irregularPhase = .explanation
                irregularDidFinish = false
                focusedInput = nil
            } label: {
                Label("All irregular verbs", systemImage: "chevron.left")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(palette.accent)
            }
            .buttonStyle(.plain)

            if irregularPhase == .explanation {
                irregularExplanation(lesson)
            } else if irregularDidFinish {
                irregularCompletionCard(lesson)
            } else {
                irregularExerciseCard(lesson)
            }
        }
    }

    private func irregularExplanation(_ lesson: IrregularVerbLesson) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 12) {
                Image(systemName: lesson.icon)
                    .font(.system(size: 24))
                    .foregroundStyle(palette.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text(lesson.infinitive)
                        .font(.system(size: 26, weight: .semibold, design: .serif))
                    Text(lesson.english)
                        .font(.system(size: 13))
                        .foregroundStyle(palette.muted)
                }
            }

            Text("PRESENT TENSE")
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundStyle(palette.muted)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(lesson.conjugations) { row in
                    HStack {
                        Text(row.pronoun)
                            .foregroundStyle(palette.muted)
                        Spacer()
                        Text(row.form)
                            .fontWeight(.bold)
                        speakerButton(for: "\(row.pronoun) \(row.form)", small: true)
                    }
                    .font(.system(size: 16))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(palette.background)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }

            Text(lesson.explanation)
                .font(.system(size: 15))
                .foregroundStyle(palette.ink)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 10) {
                Text("EXAMPLES")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(palette.muted)
                ForEach(lesson.examples) { example in
                    HStack(alignment: .top, spacing: 8) {
                        speakerButton(for: example.french)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(example.french)
                                .font(.system(size: 17, weight: .medium, design: .serif))
                            Text(example.english)
                                .font(.system(size: 13))
                                .foregroundStyle(palette.muted)
                        }
                    }
                }
            }

            completionButton("Start five-sentence test", prominent: true) {
                startIrregularExercise(lesson)
            }
        }
        .cardSurface(palette)
    }

    private func irregularExerciseCard(_ lesson: IrregularVerbLesson) -> some View {
        let exercise = irregularDeck.indices.contains(irregularIndex) ? irregularDeck[irregularIndex] : nil
        return VStack(alignment: .leading, spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("SENTENCE TEST")
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(palette.muted)
                    Text("\(min(irregularIndex + 1, irregularDeck.count))/\(irregularDeck.count)")
                        .font(.system(size: 13))
                        .foregroundStyle(palette.muted)
                }
                Spacer()
                Text("\(irregularCorrectCount) correct")
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundStyle(palette.muted)
            }

            if let exercise {
                Text(exercise.prompt)
                    .font(.system(size: 21, weight: .medium, design: .serif))
                    .foregroundStyle(palette.ink)

                Text("\(exercise.prefix) _____ \(exercise.suffix)")
                    .font(.system(size: 18))
                    .foregroundStyle(palette.ink)

                HStack(spacing: 8) {
                    TextField("Type the correct verb", text: $irregularAnswer)
                        .font(.system(size: 18))
                        .foregroundStyle(palette.ink)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(palette.background)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.line, lineWidth: 1.5))
#if os(iOS)
                        .textInputAutocapitalization(.never)
#endif
                        .autocorrectionDisabled()
                        .disabled(irregularDidCheckAnswer)
                        .submitLabel(.go)
                        .onSubmit(submitIrregularAnswer)

                    Button(irregularDidCheckAnswer ? "Next" : "Check") {
                        submitIrregularAnswer()
                    }
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(palette.accentInk)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(palette.accent)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .buttonStyle(.plain)
                }

                HStack(spacing: 6) {
                    ForEach(["é", "è", "ê", "â", "ç", "à", "ô"], id: \.self) { accent in
                        Button(accent) {
                            irregularAnswer.append(accent)
                        }
                        .font(.system(size: 16))
                        .foregroundStyle(palette.ink)
                        .frame(width: 38, height: 34)
                        .background(palette.card)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.line, lineWidth: 1))
                        .buttonStyle(.plain)
                    }
                }

                if let irregularFeedback {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(irregularFeedback.heading)
                            .font(.system(size: 16, weight: .bold))
                        HStack(alignment: .top, spacing: 8) {
                            speakerButton(for: exercise.french)
                            Text(exercise.french)
                                .font(.system(size: 17))
                                .foregroundStyle(palette.ink)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(irregularFeedback.tone.background(in: palette))
                    .foregroundStyle(irregularFeedback.tone.foreground(in: palette))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                HStack {
                    Button("I don't know, show me") {
                        if !irregularDidCheckAnswer { checkIrregularAnswer(rawAnswer: "") }
                    }
                    Spacer()
                    Button("Restart test") {
                        startIrregularExercise(lesson)
                    }
                }
                .font(.system(size: 13))
                .foregroundStyle(palette.accent)
                .buttonStyle(.plain)
                .underline()
            }
        }
        .cardSurface(palette)
    }

    private func irregularCompletionCard(_ lesson: IrregularVerbLesson) -> some View {
        let percent = irregularDeck.isEmpty ? 0 : Int((Double(irregularCorrectCount) / Double(irregularDeck.count) * 100).rounded())
        let verdict = percent >= 90 ? "Excellent" : percent >= 70 ? "Good work" : percent >= 50 ? "Getting there" : "Worth another go"

        return VStack(spacing: 14) {
            Text("Sentence test complete")
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundStyle(palette.muted)
            Text("\(irregularCorrectCount) / \(irregularDeck.count)")
                .font(.system(size: 48, weight: .semibold, design: .serif))
                .foregroundStyle(palette.ink)
            Text("\(verdict) · \(percent)%")
                .font(.system(size: 14))
                .foregroundStyle(palette.muted)

            completionButton("Test \(lesson.infinitive) again", prominent: true) {
                startIrregularExercise(lesson)
            }
            completionButton("Review the explanation", prominent: false) {
                irregularPhase = .explanation
                irregularDidFinish = false
            }
            completionButton("Choose another verb", prominent: false) {
                selectedIrregularVerb = nil
                irregularPhase = .explanation
                irregularDidFinish = false
            }
        }
        .cardSurface(palette)
    }

    @ViewBuilder
    private var situationsPractice: some View {
        if let selectedSituation {
            situationWalkthrough(selectedSituation)
        } else {
            situationPicker
        }
    }

    private var situationPicker: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Choose a situation")
                .font(.system(size: 26, weight: .semibold, design: .serif))
                .foregroundStyle(palette.ink)

            Text("Practice each conversation in order, one step at a time.")
                .font(.system(size: 14))
                .foregroundStyle(palette.muted)

            ForEach(SituationData.all) { scenario in
                Button {
                    startSituation(scenario)
                } label: {
                    HStack(spacing: 16) {
                        Image(systemName: scenario.icon)
                            .font(.system(size: 27, weight: .medium))
                            .foregroundStyle(palette.accent)
                            .frame(width: 58, height: 58)
                            .background(palette.background)
                            .clipShape(RoundedRectangle(cornerRadius: 14))

                        VStack(alignment: .leading, spacing: 4) {
                            Text(scenario.title)
                                .font(.system(size: 19, weight: .semibold, design: .serif))
                                .foregroundStyle(palette.ink)
                            Text(scenario.subtitle)
                                .font(.system(size: 13))
                                .foregroundStyle(palette.muted)
                        }

                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(palette.muted)
                    }
                    .padding(16)
                    .background(palette.card)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(scenario.title): \(scenario.subtitle)")
            }
        }
    }

    private func situationWalkthrough(_ scenario: SituationScenario) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            Button {
                selectedSituation = nil
                focusedInput = nil
            } label: {
                Label("All situations", systemImage: "chevron.left")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(palette.accent)
            }
            .buttonStyle(.plain)

            HStack(spacing: 12) {
                Image(systemName: scenario.icon)
                    .font(.system(size: 24))
                    .foregroundStyle(palette.accent)
                Text(scenario.title)
                    .font(.system(size: 26, weight: .semibold, design: .serif))
                    .foregroundStyle(palette.ink)
            }

            if !situationDidFinish, let step = currentSituationStep {
                VStack(alignment: .leading, spacing: 5) {
                    Text("STEP \(situationStepIndex + 1) OF \(scenario.steps.count) · \(step.title.uppercased())")
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .tracking(0.7)
                        .foregroundStyle(palette.muted)
                    Text(step.guide)
                        .font(.system(size: 14))
                        .foregroundStyle(palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            situationProgress(for: scenario)

            if situationDidFinish {
                situationCompletionCard(scenario)
            } else if let step = currentSituationStep, let prompt = currentSituationPrompt {
                situationPromptCard(prompt, step: step)
            }

            if !situationDidFinish {
                Text(scenario.introduction)
                    .font(.system(size: 13))
                    .foregroundStyle(palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func situationProgress(for scenario: SituationScenario) -> some View {
        let answered = scenario.steps.prefix(situationStepIndex).reduce(0) { $0 + $1.prompts.count } + situationPromptIndex
        let fraction = scenario.promptCount > 0
            ? CGFloat(situationDidFinish ? scenario.promptCount : answered) / CGFloat(scenario.promptCount)
            : 0

        return VStack(spacing: 5) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(palette.line)
                    Capsule().fill(palette.accent).frame(width: geometry.size.width * fraction)
                }
            }
            .frame(height: 6)

            HStack {
                Text("\(min(answered + 1, scenario.promptCount)) / \(scenario.promptCount) prompts")
                Spacer()
                Text("\(situationCorrectCount) correct")
            }
            .font(.system(size: 12, weight: .regular, design: .monospaced))
            .foregroundStyle(palette.muted)
        }
    }

    private func situationPromptCard(_ prompt: SituationPrompt, step: SituationStep) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Listen to the question")
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .tracking(1)
                .textCase(.uppercase)
                .foregroundStyle(palette.muted)

            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(prompt.questionFrench)
                        .font(.system(size: 20, weight: .medium, design: .serif))
                        .foregroundStyle(palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("ENGLISH")
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(palette.muted)
                    Text(prompt.questionEnglish)
                        .font(.system(size: 14))
                        .foregroundStyle(palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                speakerButton(for: prompt.questionFrench)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text("YOUR REPLY")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .tracking(1)
                    .foregroundStyle(palette.muted)
                Text(situationCue(for: prompt))
                    .font(.system(size: 21, weight: .medium, design: .serif))
                    .foregroundStyle(palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 8) {
                TextField("Type your reply in French", text: $situationAnswer)
                    .font(.system(size: 18))
                    .foregroundStyle(palette.ink)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(palette.background)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.line, lineWidth: 1.5))
#if os(iOS)
                    .textInputAutocapitalization(.never)
#endif
                    .autocorrectionDisabled()
                    .submitLabel(.go)
                    .focused($focusedInput, equals: .situation)
                    .disabled(situationDidCheckAnswer)
                    .onSubmit(submitSituationAnswer)

                microphoneControl(localeIdentifier: "fr-FR", answer: $situationAnswer)
                    .disabled(situationDidCheckAnswer)

                Button(situationDidCheckAnswer ? situationNextTitle(for: step) : "Check") {
                    submitSituationAnswer()
                }
                .disabled(speechInput.isRecording || speechInput.isRequestingAccess || speechInput.isFinalizing)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(palette.accentInk)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(palette.accent)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .buttonStyle(.plain)
            }

            speechStatus

            HStack(spacing: 6) {
                ForEach(["é", "è", "ê", "â", "ç", "à", "ô"], id: \.self) { accent in
                    Button(accent) {
                        situationAnswer.append(accent)
                        focusInput(.situation)
                    }
                    .font(.system(size: 16))
                    .foregroundStyle(palette.ink)
                    .frame(width: 38, height: 34)
                    .background(palette.card)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.line, lineWidth: 1))
                    .buttonStyle(.plain)
                }
            }

            if let situationFeedback {
                VStack(alignment: .leading, spacing: 8) {
                    Text(situationFeedback.heading)
                        .font(.system(size: 16, weight: .bold))
                    HStack(alignment: .top, spacing: 8) {
                        speakerButton(for: situationAnswer(for: prompt))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(situationAnswer(for: prompt))
                                .font(.system(size: 17))
                                .foregroundStyle(palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            Text("ENGLISH")
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .foregroundStyle(palette.muted)
                            Text(situationCue(for: prompt))
                                .font(.system(size: 14))
                                .foregroundStyle(palette.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(situationFeedback.tone.background(in: palette))
                .foregroundStyle(situationFeedback.tone.foreground(in: palette))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            HStack {
                Button("I don't know, show me") {
                    if !situationDidCheckAnswer { checkSituationAnswer(rawAnswer: "") }
                }
                Spacer()
                Button("Restart situation") {
                    if let selectedSituation {
                        startSituation(selectedSituation)
                    }
                }
            }
            .font(.system(size: 13))
            .foregroundStyle(palette.accent)
            .buttonStyle(.plain)
            .underline()
        }
        .cardSurface(palette)
    }

    private func situationNextTitle(for step: SituationStep) -> String {
        guard let scenario = selectedSituation else { return "Next" }
        let isLastPrompt = situationPromptIndex == step.prompts.count - 1
        let isLastStep = situationStepIndex == scenario.steps.count - 1
        if isLastPrompt && isLastStep { return "Finish" }
        return isLastPrompt ? "Next step" : "Next"
    }

    private func situationCompletionCard(_ scenario: SituationScenario) -> some View {
        let percent = scenario.promptCount == 0 ? 0 : Int((Double(situationCorrectCount) / Double(scenario.promptCount) * 100).rounded())
        let verdict = percent >= 90 ? "Excellent" : percent >= 70 ? "Good work" : percent >= 50 ? "Getting there" : "Worth another go"

        return VStack(spacing: 14) {
            Text("Situation complete")
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundStyle(palette.muted)
            Text("\(situationCorrectCount) / \(scenario.promptCount)")
                .font(.system(size: 48, weight: .semibold, design: .serif))
                .foregroundStyle(palette.ink)
            Text("\(verdict) · \(percent)% · \(situationMissed.count) missed")
                .font(.system(size: 14))
                .foregroundStyle(palette.muted)

            completionButton("Practice this situation again", prominent: true) {
                startSituation(scenario)
            }

            if !situationMissed.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(situationMissed) { prompt in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(situationCue(for: prompt))
                                .foregroundStyle(palette.muted)
                            HStack {
                                Text(situationAnswer(for: prompt))
                                    .fontWeight(.semibold)
                                Spacer()
                                speakerButton(for: situationAnswer(for: prompt), small: true)
                            }
                            .foregroundStyle(palette.ink)
                        }
                        .font(.system(size: 13))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 12)
                .overlay(alignment: .top) {
                    Rectangle().fill(palette.line).frame(height: 1)
                }
            }
        }
        .multilineTextAlignment(.center)
        .cardSurface(palette)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(wordSet.heading)
                .font(.system(size: 26, weight: .semibold, design: .serif))
                .foregroundStyle(palette.ink)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 0) {
                    ForEach(WordSet.allCases) { option in
                        segment(option.title, selected: wordSet == option) {
                            selectSet(option)
                        }
                    }
                }
                .clipShape(Capsule())
                .overlay(Capsule().stroke(palette.line, lineWidth: 1))

                HStack(spacing: 0) {
                    ForEach(Direction.allCases) { option in
                        segment(option.title, selected: direction == option) {
                            setDirection(option)
                        }
                    }
                }
                .fixedSize(horizontal: true, vertical: false)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(palette.line, lineWidth: 1))

                Button {
                    autoSpeak.toggle()
                } label: {
                    Text(autoSpeak ? "Auto-play on" : "Auto-play off")
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundStyle(autoSpeak ? palette.accent : palette.muted)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .overlay(Capsule().stroke(autoSpeak ? palette.accent : palette.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(autoSpeak ? "Turn auto-play off" : "Turn auto-play on")
            }
        }
    }

    private var progress: some View {
        VStack(spacing: 5) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(palette.line)
                    Capsule()
                        .fill(palette.accent)
                        .frame(width: geometry.size.width * progressFraction)
                }
            }
            .frame(height: 6)

            HStack {
                Text(progressLabel)
                Spacer()
                Text("\(correctCount) correct")
            }
            .font(.system(size: 12, weight: .regular, design: .monospaced))
            .foregroundStyle(palette.muted)
        }
    }

    @ViewBuilder
    private var card: some View {
        if didFinish {
            completionCard
        } else if let word = currentWord {
            questionCard(for: word)
        } else {
            VStack(spacing: 12) {
                ProgressView()
                Text("Preparing your vocabulary…")
                    .font(.system(size: 14))
                    .foregroundStyle(palette.muted)
            }
            .frame(maxWidth: .infinity, minHeight: 180)
            .cardSurface(palette)
        }
    }

    private func questionCard(for word: VocabWord) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(questionLabel(for: word))
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .tracking(1)
                .textCase(.uppercase)
                .foregroundStyle(palette.muted)

            HStack(spacing: 12) {
                Text(direction == .englishToFrench ? englishPrompt(for: word) : word.french)
                    .font(.system(size: 28, weight: .medium, design: .serif))
                    .foregroundStyle(palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if direction == .frenchToEnglish {
                    speakerButton(for: word.french)
                }
            }

            HStack(spacing: 8) {
                TextField("", text: $answer)
                    .font(.system(size: 18))
                    .foregroundStyle(palette.ink)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(palette.background)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.line, lineWidth: 1.5))
#if os(iOS)
                    .textInputAutocapitalization(.never)
#endif
                    .autocorrectionDisabled()
                    .submitLabel(.go)
                    .focused($focusedInput, equals: .word)
                    .disabled(didCheckAnswer)
                    .onSubmit(submitAnswer)
                    .accessibilityLabel("Your answer")

                microphoneControl(
                    localeIdentifier: direction == .englishToFrench ? "fr-FR" : "en-US",
                    answer: $answer
                )
                .disabled(didCheckAnswer)

                Button(action: submitAnswer) {
                    Text(didCheckAnswer ? "Next" : "Check")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(palette.accentInk)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                        .background(palette.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .disabled(speechInput.isRecording || speechInput.isRequestingAccess || speechInput.isFinalizing)
                .buttonStyle(.plain)
            }

            speechStatus

            if direction == .englishToFrench {
                HStack(spacing: 6) {
                    ForEach(["é", "è", "ê", "â", "ç", "à", "ô"], id: \.self) { accent in
                        Button(accent) {
                            answer.append(accent)
                            focusInput(.word)
                        }
                        .font(.system(size: 16))
                        .foregroundStyle(palette.ink)
                        .frame(width: 38, height: 34)
                        .background(palette.card)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.line, lineWidth: 1))
                        .buttonStyle(.plain)
                        .accessibilityLabel("Insert \(accent)")
                    }
                }
            }

            if let feedback {
                feedbackView(feedback, for: word)
            }

            HStack(spacing: 10) {
                Button("I don't know, show me") {
                    if !didCheckAnswer { checkAnswer(rawAnswer: "") }
                }
                Spacer(minLength: 0)
                Button("Restart this group") {
                    startGroup(groupIndex)
                }
            }
            .font(.system(size: 13))
            .foregroundStyle(palette.accent)
            .buttonStyle(.plain)
            .underline()
        }
        .cardSurface(palette)
    }

    private var completionCard: some View {
        let total = max(deck.count, 1)
        let percent = Int((Double(correctCount) / Double(total) * 100).rounded())
        let verdict = percent >= 90 ? "Excellent" : percent >= 70 ? "Good work" : percent >= 50 ? "Getting there" : "Worth another go"
        let isLastGroup = groupIndex >= groupCount - 1

        return VStack(spacing: 14) {
            Text(isReview ? "Review of group \(groupIndex + 1) complete" : "Group \(groupIndex + 1) of \(groupCount) complete")
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .tracking(1)
                .textCase(.uppercase)
                .foregroundStyle(palette.muted)

            Text("\(correctCount) / \(deck.count)")
                .font(.system(size: 48, weight: .semibold, design: .serif))
                .foregroundStyle(palette.ink)
                .monospacedDigit()

            Text("\(verdict) · \(percent)% · \(missed.isEmpty ? "nothing missed" : "\(missed.count) missed")")
                .font(.system(size: 13))
                .foregroundStyle(palette.muted)
                .multilineTextAlignment(.center)

            VStack(spacing: 8) {
                if isLastGroup {
                    completionButton("Start again with a new shuffle", prominent: true) {
                        makeNewOrder()
                        startGroup(0)
                    }
                } else {
                    completionButton("Next \(min(groupSize, fullOrder.count - (groupIndex + 1) * groupSize)) →", prominent: true) {
                        startGroup(groupIndex + 1)
                    }
                }

                completionButton("Repeat these \(min(groupSize, fullOrder.count - groupIndex * groupSize))", prominent: false) {
                    startGroup(groupIndex)
                }

                if !missed.isEmpty {
                    completionButton("Practice the \(missed.count) I missed", prominent: false) {
                        startReview()
                    }
                }
            }

            if isLastGroup && !isReview {
                Text("That was the last group in this set.")
                    .font(.system(size: 13))
                    .foregroundStyle(palette.muted)
            }

            if !missed.isEmpty {
                VStack(spacing: 6) {
                    ForEach(missed) { word in
                        HStack(alignment: .top, spacing: 10) {
                            Text(englishPrompt(for: word))
                                .frame(maxWidth: .infinity, alignment: .leading)
                            HStack(spacing: 5) {
                                speakerButton(for: word.french, small: true)
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text(word.french)
                                        .fontWeight(.bold)
                                    Text("· \(word.pronunciation)")
                                        .font(.system(size: 11, design: .monospaced))
                                        .foregroundStyle(palette.muted)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                        .font(.system(size: 13))
                        .foregroundStyle(palette.ink)
                    }
                }
                .padding(.top, 12)
                .overlay(alignment: .top) {
                    Rectangle().fill(palette.line).frame(height: 1)
                }
            }
        }
        .multilineTextAlignment(.center)
        .cardSurface(palette)
    }

    private func feedbackView(_ result: Feedback, for word: VocabWord) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(result.heading)
                .font(.system(size: 16, weight: .bold))

            HStack(spacing: 8) {
                speakerButton(for: word.french)
                Text("\(word.french) = \(englishPrompt(for: word))")
                    .font(.system(size: 16))
                    .foregroundStyle(palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Text(word.pronunciation)
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(palette.muted)

            let details = [word.gender.map(genderName), word.note].compactMap { $0 }
            if !details.isEmpty {
                Text(details.joined(separator: " · "))
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(result.tone.background(in: palette))
        .foregroundStyle(result.tone.foreground(in: palette))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .accessibilityElement(children: .combine)
    }

    private func speakerButton(for text: String, small: Bool = false) -> some View {
        Button {
            speakFrench(text)
        } label: {
            Image(systemName: "speaker.wave.2")
                .font(.system(size: small ? 12 : 15, weight: .medium))
                .foregroundStyle(palette.accent)
                .frame(width: small ? 26 : 34, height: small ? 26 : 34)
                .background(palette.card)
                .clipShape(Circle())
                .overlay(Circle().stroke(palette.accent, lineWidth: small ? 1 : 1.5))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Listen to \(text)")
    }

    private func speakFrench(_ phrase: String) {
        speaker.speak(phrase, gender: selectedVoice.gender, rate: selectedPace.rate)
    }

    private func situationCue(for prompt: SituationPrompt) -> String {
        guard !prompt.cueEnglish.contains("[name]") else {
            let reservationCue = "under the name [name]"
            if trimmedLearnerName.isEmpty {
                return prompt.cueEnglish.replacingOccurrences(of: reservationCue, with: "under my name")
            }
            return prompt.cueEnglish.replacingOccurrences(of: "[name]", with: trimmedLearnerName)
        }
        return prompt.cueEnglish
    }

    private func situationAnswer(for prompt: SituationPrompt) -> String {
        guard prompt.answerFrench.contains("[name]") else { return prompt.answerFrench }
        if trimmedLearnerName.isEmpty {
            return prompt.answerFrench.replacingOccurrences(of: " au nom de [name]", with: " à mon nom")
        }
        return prompt.answerFrench.replacingOccurrences(of: "[name]", with: trimmedLearnerName)
    }

    private func segment(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundStyle(selected ? palette.accentInk : palette.muted)
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity)
                .background(selected ? palette.accent : Color.clear)
        }
        .buttonStyle(.plain)
    }

    private func completionButton(_ title: String, prominent: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(prominent ? palette.accentInk : palette.accent)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .background(prominent ? palette.accent : palette.card)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay {
                    if !prominent {
                        RoundedRectangle(cornerRadius: 10).stroke(palette.accent, lineWidth: 1.5)
                    }
                }
        }
        .buttonStyle(.plain)
    }

    private var progressFraction: CGFloat {
        guard !deck.isEmpty else { return 0 }
        return didFinish ? 1 : CGFloat(index) / CGFloat(deck.count)
    }

    private var progressLabel: String {
        let group = isReview ? "Review of group \(groupIndex + 1)" : "Group \(groupIndex + 1) of \(groupCount)"
        return "\(group) · \(min(index + 1, deck.count)) / \(deck.count)"
    }

    private func questionLabel(for word: VocabWord) -> String {
        guard direction == .englishToFrench else { return "Type the English meaning of" }
        if word.type == "n" {
            return "Type the French noun, with le, la, l' or les, for"
        }
        return word.type == "v" ? "Type the French verb for" : "Type the French for"
    }

    private func englishPrompt(for word: VocabWord) -> String {
        let meaning = word.english.replacingOccurrences(of: ";", with: ",")
        return word.type == "v" ? "to \(meaning)" : meaning
    }

    private func genderName(_ gender: String) -> String {
        switch gender {
        case "m": "masculine"
        case "f": "feminine"
        case "m/f": "masculine or feminine"
        case "m pl": "masculine plural"
        case "f pl": "feminine plural"
        default: gender
        }
    }

    private func focusInput(_ field: InputField) {
        let isVisible: Bool
        switch field {
        case .name:
            isVisible = practiceTab == .settings
        case .word:
            isVisible = practiceTab == .words
        case .sentence:
            isVisible = practiceTab == .sentences
        case .situation:
            isVisible = practiceTab == .situations && selectedSituation != nil && !situationDidFinish
        }
        if isVisible {
            focusedInput = field
        }
    }

    private func microphoneControl(
        localeIdentifier: String,
        answer: Binding<String>
    ) -> some View {
        Button {
            if speechInput.isRecording {
                speechInput.stop()
            } else if speechInput.isRequestingAccess || speechInput.isFinalizing {
                speechInput.cancel()
            } else {
                focusedInput = nil
                speechInput.start(
                    localeIdentifier: localeIdentifier,
                    onRecordingStarted: { answer.wrappedValue = "" },
                    onTranscription: { answer.wrappedValue = $0 }
                )
            }
        } label: {
            Image(systemName: speechInput.isRecording ? "stop.fill" : "mic.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(speechInput.isRecording ? palette.accentInk : palette.accent)
                .frame(width: 42, height: 42)
                .background(speechInput.isRecording ? palette.accent : palette.card)
                .clipShape(Circle())
                .overlay(Circle().stroke(palette.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(speechInput.isRecording ? "Stop listening" : "Start listening")
    }

    @ViewBuilder
    private var speechStatus: some View {
        if speechInput.isRecording {
            Label("Listening — tap the stop button when finished", systemImage: "waveform")
                .foregroundStyle(palette.accent)
                .font(.system(size: 12, weight: .medium))
        } else if speechInput.isRequestingAccess {
            Text("Waiting for microphone and speech access…")
                .foregroundStyle(palette.muted)
                .font(.system(size: 12))
        } else if speechInput.isFinalizing {
            Text("Finishing transcription…")
                .foregroundStyle(palette.muted)
                .font(.system(size: 12))
        } else if let errorMessage = speechInput.errorMessage {
            Text(errorMessage)
                .foregroundStyle(palette.bad)
                .font(.system(size: 12))
                .fixedSize(horizontal: false, vertical: true)
        } else {
            Text("Hold the microphone to speak your answer.")
                .foregroundStyle(palette.muted)
                .font(.system(size: 12))
        }
    }

    private func selectSet(_ newSet: WordSet) {
        wordSet = newSet
        savedWordSet = newSet.rawValue
        if !restoreOrder() {
            makeNewOrder()
        }
        startGroup(groupIndex)
    }

    private func setDirection(_ newDirection: Direction) {
        direction = newDirection
        startGroup(groupIndex)
    }

    private func restoreOrder() -> Bool {
        let pool = words(for: wordSet)
        let lookup = Dictionary(uniqueKeysWithValues: pool.map { ($0.french, $0) })
        guard
            let saved = UserDefaults.standard.dictionary(forKey: "prog-\(wordSet.rawValue)"),
            let ids = saved["o"] as? [String],
            ids.count == lookup.count,
            Set(ids).count == lookup.count,
            ids.allSatisfy({ lookup[$0] != nil })
        else {
            return false
        }

        fullOrder = ids.compactMap { lookup[$0] }
        let savedGroup = saved["bi"] as? Int ?? 0
        groupIndex = min(max(savedGroup, 0), groupCount - 1)
        return true
    }

    private func makeNewOrder() {
        fullOrder = words(for: wordSet).shuffled()
        groupIndex = 0
        saveProgress()
    }

    private func saveProgress() {
        UserDefaults.standard.set(
            ["o": fullOrder.map(\.french), "bi": groupIndex],
            forKey: "prog-\(wordSet.rawValue)"
        )
    }

    private func startGroup(_ requestedIndex: Int) {
        guard !fullOrder.isEmpty else { return }
        groupIndex = min(max(requestedIndex, 0), groupCount - 1)
        isReview = false
        saveProgress()
        let start = groupIndex * groupSize
        let end = min(start + groupSize, fullOrder.count)
        run(Array(fullOrder[start..<end]))
    }

    private func startReview() {
        isReview = true
        run(missed)
    }

    private func run(_ words: [VocabWord]) {
        deck = words.shuffled()
        index = 0
        correctCount = 0
        missed = []
        answer = ""
        feedback = nil
        didCheckAnswer = false
        didFinish = false
        focusInput(.word)
    }

    private func submitAnswer() {
        if didCheckAnswer {
            advance()
        } else {
            checkAnswer(rawAnswer: answer)
        }
    }

    private func checkAnswer(rawAnswer: String) {
        guard let word = currentWord else { return }
        let value = clean(rawAnswer)
        var heading = "Not quite"
        var tone: Feedback.Tone = .incorrect
        var isCorrect = false

        if direction == .englishToFrench {
            if word.type != "n" {
                if value == word.french {
                    heading = "Correct"
                    tone = .correct
                    isCorrect = true
                } else if !value.isEmpty && withoutAccents(value) == withoutAccents(word.french) {
                    heading = "Correct, but mind the accent"
                    tone = .accent
                    isCorrect = true
                }
            } else {
                let (typedArticle, typedNoun) = splitArticle(value)
                let (expectedArticle, expectedNoun) = splitArticle(word.french)
                let same = typedNoun == expectedNoun
                let close = !typedNoun.isEmpty && withoutAccents(typedNoun) == withoutAccents(expectedNoun)
                if close && typedArticle == expectedArticle {
                    if same {
                        heading = "Correct"
                        tone = .correct
                    } else {
                        heading = "Correct, but mind the accent"
                        tone = .accent
                    }
                    isCorrect = true
                } else if close && typedArticle.isEmpty {
                    heading = "Right word, but add the article"
                    tone = .accent
                } else if close {
                    heading = "Right word, wrong article"
                    tone = .accent
                }
            }
        } else {
            let options = word.english
                .components(separatedBy: CharacterSet(charactersIn: ";,"))
                .map(clean)
                .filter { !$0.isEmpty }
            if !value.isEmpty && options.contains(where: { $0 == value || withoutAccents($0) == withoutAccents(value) }) {
                heading = "Correct"
                tone = .correct
                isCorrect = true
            }
        }

        if rawAnswer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            heading = "Here it is"
        }
        if isCorrect {
            correctCount += 1
        } else {
            missed.append(word)
        }
        feedback = Feedback(heading: heading, tone: tone)
        didCheckAnswer = true
        focusedInput = nil

        if autoSpeak {
            speakFrench(word.french)
        }
    }

    private func advance() {
        index += 1
        guard index < deck.count else {
            didFinish = true
            focusedInput = nil
            return
        }
        answer = ""
        feedback = nil
        didCheckAnswer = false
        focusInput(.word)
        if autoSpeak && direction == .frenchToEnglish, let word = currentWord {
            speakFrench(word.french)
        }
    }

    private func clean(_ input: String) -> String {
        var value = input.lowercased()
            .replacingOccurrences(of: "’", with: "'")
            .replacingOccurrences(of: "‘", with: "'")
            .replacingOccurrences(of: "`", with: "'")
            .replacingOccurrences(of: #"\(.*?\)"#, with: "", options: .regularExpression)
        if value.hasPrefix("to ") { value.removeFirst(3) }
        if value.hasPrefix("the ") { value.removeFirst(4) }
        let allowed = CharacterSet.letters
            .union(.whitespaces)
            .union(CharacterSet(charactersIn: "'-"))
        let scalars = value.unicodeScalars.filter { allowed.contains($0) }
        value = String(String.UnicodeScalarView(scalars))
        value = value.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        return value.replacingOccurrences(of: "l' ", with: "l'").trimmingCharacters(in: .whitespaces)
    }

    private func withoutAccents(_ value: String) -> String {
        String(value.lowercased().decomposedStringWithCanonicalMapping.unicodeScalars.filter {
            !CharacterSet.nonBaseCharacters.contains($0)
        })
    }

    private func splitArticle(_ value: String) -> (String, String) {
        for article in ["le ", "la ", "les ", "l'"] where value.hasPrefix(article) {
            return (article.trimmingCharacters(in: .whitespaces), String(value.dropFirst(article.count)).trimmingCharacters(in: .whitespaces))
        }
        return ("", value)
    }

    private func dismissKeyboard() {
#if os(iOS)
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
#endif
    }

    private func words(for set: WordSet) -> [VocabWord] {
        let matchingWords = VocabularyData.all.filter { set == .all || $0.category == set.rawValue }
        guard learningLevel == .basic else { return matchingWords }

        var counts: [String: Int] = [:]
        return matchingWords.filter { word in
            let count = counts[word.category, default: 0]
            guard count < 10 else { return false }
            counts[word.category] = count + 1
            return true
        }
    }

    private func setBatchSize(_ size: Int) {
        guard learningLevel != .basic || size == 10 else { return }
        guard size != batchSize else { return }
        batchSize = size
        groupIndex = 0
        sentenceGroupIndex = 0
        startGroup(0)
        startSentenceGroup(0)
    }

    private func startIrregularVerb(_ lesson: IrregularVerbLesson) {
        selectedIrregularVerb = lesson
        irregularPhase = .explanation
        irregularDidFinish = false
        irregularAnswer = ""
        irregularFeedback = nil
        irregularDidCheckAnswer = false
        irregularCorrectCount = 0
        irregularMissed = []
        irregularDeck = []
        irregularIndex = 0
        if autoSpeak, let firstConjugation = lesson.conjugations.first {
            speakFrench("\(firstConjugation.pronoun) \(firstConjugation.form)")
        }
    }

    private func startIrregularExercise(_ lesson: IrregularVerbLesson) {
        irregularDeck = lesson.exercises.shuffled()
        irregularIndex = 0
        irregularCorrectCount = 0
        irregularMissed = []
        irregularAnswer = ""
        irregularFeedback = nil
        irregularDidCheckAnswer = false
        irregularDidFinish = false
        irregularPhase = .exercise
        if autoSpeak, let exercise = irregularDeck.first {
            speakFrench(exercise.french)
        }
    }

    private func submitIrregularAnswer() {
        if irregularDidCheckAnswer {
            advanceIrregularExercise()
        } else {
            checkIrregularAnswer(rawAnswer: irregularAnswer)
        }
    }

    private func checkIrregularAnswer(rawAnswer: String) {
        guard irregularDeck.indices.contains(irregularIndex) else { return }
        let exercise = irregularDeck[irregularIndex]
        let value = clean(rawAnswer)
        let accepted = ([exercise.answer] + exercise.alternatives).map(clean)
        var heading = "Not quite"
        var tone: Feedback.Tone = .incorrect
        var isCorrect = false

        if !value.isEmpty && accepted.contains(where: { $0 == value || withoutAccents($0) == withoutAccents(value) }) {
            heading = "Correct"
            tone = .correct
            isCorrect = true
        } else if value.isEmpty {
            heading = "Here it is"
        } else if accepted.contains(where: { withoutAccents($0) == withoutAccents(value) }) {
            heading = "Correct, but mind the accent"
            tone = .accent
            isCorrect = true
        }

        if isCorrect {
            irregularCorrectCount += 1
        } else {
            irregularMissed.append(exercise)
        }
        irregularFeedback = Feedback(heading: heading, tone: tone)
        irregularDidCheckAnswer = true
        focusedInput = nil
        if autoSpeak {
            speakFrench(exercise.french)
        }
    }

    private func advanceIrregularExercise() {
        irregularIndex += 1
        guard irregularIndex < irregularDeck.count else {
            irregularDidFinish = true
            focusedInput = nil
            return
        }
        irregularAnswer = ""
        irregularFeedback = nil
        irregularDidCheckAnswer = false
        if autoSpeak, irregularDeck.indices.contains(irregularIndex) {
            speakFrench(irregularDeck[irregularIndex].french)
        }
    }

    private func startSentenceGroup(_ requestedIndex: Int) {
        if sentenceFullOrder.isEmpty {
            sentenceFullOrder = sentenceExercises.shuffled()
        }
        let count = max(1, (sentenceFullOrder.count + groupSize - 1) / groupSize)
        sentenceGroupIndex = min(max(requestedIndex, 0), count - 1)
        sentenceIsReview = false
        let start = sentenceGroupIndex * groupSize
        let end = min(start + groupSize, sentenceFullOrder.count)
        runSentences(Array(sentenceFullOrder[start..<end]))
    }

    private func runSentences(_ exercises: [SentenceExercise]) {
        sentenceDeck = exercises.shuffled()
        sentenceIndex = 0
        sentenceCorrectCount = 0
        sentenceMissed = []
        sentenceAnswer = ""
        sentenceFeedback = nil
        sentenceDidCheckAnswer = false
        sentenceDidFinish = false
        focusInput(.sentence)
    }

    private func submitSentenceAnswer() {
        if sentenceDidCheckAnswer {
            advanceSentence()
        } else {
            checkSentenceAnswer(rawAnswer: sentenceAnswer)
        }
    }

    private func checkSentenceAnswer(rawAnswer: String) {
        guard let exercise = currentSentence else { return }
        let value = clean(rawAnswer)
        let accepted = ([exercise.answer] + exercise.alternatives).map(clean)
        var heading = "Not quite"
        var tone: Feedback.Tone = .incorrect
        var isCorrect = false

        if !value.isEmpty && accepted.contains(where: { $0 == value || withoutAccents($0) == withoutAccents(value) }) {
            heading = "Correct"
            tone = .correct
            isCorrect = true
        } else if value.isEmpty {
            heading = "Here it is"
        } else if accepted.contains(where: { withoutAccents($0) == withoutAccents(value) }) {
            heading = "Correct, but mind the accent"
            tone = .accent
            isCorrect = true
        }

        if isCorrect {
            sentenceCorrectCount += 1
        } else {
            sentenceMissed.append(exercise)
        }
        sentenceFeedback = Feedback(heading: heading, tone: tone)
        sentenceDidCheckAnswer = true
        focusedInput = nil
        if autoSpeak {
            speakFrench(exercise.french)
        }
    }

    private func advanceSentence() {
        sentenceIndex += 1
        guard sentenceIndex < sentenceDeck.count else {
            sentenceDidFinish = true
            focusedInput = nil
            return
        }
        sentenceAnswer = ""
        sentenceFeedback = nil
        sentenceDidCheckAnswer = false
        focusInput(.sentence)
        if autoSpeak, let exercise = currentSentence {
            speakFrench(exercise.french)
        }
    }

    private func startSituation(_ scenario: SituationScenario) {
        selectedSituation = scenario
        situationStepIndex = 0
        situationPromptIndex = 0
        situationCorrectCount = 0
        situationMissed = []
        situationAnswer = ""
        situationFeedback = nil
        situationDidCheckAnswer = false
        situationDidFinish = false
        focusInput(.situation)
        if autoSpeak, let prompt = scenario.steps.first?.prompts.first {
            speakFrench(prompt.questionFrench)
        }
    }

    private func submitSituationAnswer() {
        if situationDidCheckAnswer {
            advanceSituation()
        } else {
            checkSituationAnswer(rawAnswer: situationAnswer)
        }
    }

    private func checkSituationAnswer(rawAnswer: String) {
        guard let prompt = currentSituationPrompt else { return }
        let value = clean(rawAnswer)
        let expectedAnswer = situationAnswer(for: prompt)
        let accepted = ([expectedAnswer] + prompt.alternatives).map(clean)
        var heading = "Not quite"
        var tone: Feedback.Tone = .incorrect
        var isCorrect = false

        if !value.isEmpty && accepted.contains(value) {
            heading = "Correct"
            tone = .correct
            isCorrect = true
        } else if !value.isEmpty && accepted.contains(where: { withoutAccents($0) == withoutAccents(value) }) {
            heading = "Correct, but mind the accent"
            tone = .accent
            isCorrect = true
        } else if value.isEmpty {
            heading = "Here it is"
        }

        if isCorrect {
            situationCorrectCount += 1
        } else {
            situationMissed.append(prompt)
        }
        situationFeedback = Feedback(heading: heading, tone: tone)
        situationDidCheckAnswer = true
        focusedInput = nil
        if autoSpeak {
            speakFrench(expectedAnswer)
        }
    }

    private func advanceSituation() {
        guard let scenario = selectedSituation, let step = currentSituationStep else { return }
        situationAnswer = ""
        situationFeedback = nil
        situationDidCheckAnswer = false

        if situationPromptIndex + 1 < step.prompts.count {
            situationPromptIndex += 1
        } else if situationStepIndex + 1 < scenario.steps.count {
            situationStepIndex += 1
            situationPromptIndex = 0
        } else {
            situationDidFinish = true
            focusedInput = nil
            return
        }

        focusInput(.situation)
        if autoSpeak, let prompt = currentSituationPrompt {
            speakFrench(prompt.questionFrench)
        }
    }
}

private struct PresentedAlert: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

private enum InputField: Hashable {
    case name
    case word
    case sentence
    case situation
}

private enum IrregularVerbPhase {
    case explanation
    case exercise
}

private enum PracticeTab: String, CaseIterable, Identifiable {
    case words
    case sentences
    case irregular
    case situations
    case settings

    var id: String { rawValue }
    var icon: String {
        switch self {
        case .words: "text.book.closed.fill"
        case .sentences: "text.quote"
        case .irregular: "character.textbox"
        case .situations: "map.fill"
        case .settings: "gearshape.fill"
        }
    }

    var title: String {
        switch self {
        case .words: "Words"
        case .sentences: "Sentences"
        case .irregular: "Irregular"
        case .situations: "Situations"
        case .settings: "Settings"
        }
    }
}

private enum LearningLevel: String, CaseIterable, Identifiable {
    case basic
    case beginner
    case advanced

    init?(savedValue: String) {
        switch savedValue {
        case "basic":
            self = .basic
        case "beginner", "simple":
            self = .beginner
        case "advanced", "difficult":
            self = .advanced
        default:
            return nil
        }
    }

    var id: String { rawValue }
    var isPaid: Bool { self != .basic }
    var productID: String {
        switch self {
        case .basic: ""
        case .beginner: SubscriptionProduct.beginner
        case .advanced: SubscriptionProduct.advanced
        }
    }
    var listPrice: String {
        switch self {
        case .basic: "Free"
        case .beginner: "$2.99 / month"
        case .advanced: "$5.99 / month"
        }
    }
    var purchaseDescription: String {
        switch self {
        case .basic:
            "Free practice with a small vocabulary set, five sentences, and the Avoir lesson."
        case .beginner:
            "The Beginner monthly subscription unlocks larger word lists, the full beginner sentence set, and Avoir and Être."
        case .advanced:
            "The Advanced monthly subscription unlocks all practice content, including Beginner."
        }
    }
    var title: String {
        switch self {
        case .basic: "Basic"
        case .beginner: "Beginner"
        case .advanced: "Advanced"
        }
    }
    var icon: String {
        switch self {
        case .basic: "leaf"
        case .beginner: "sparkle"
        case .advanced: "flame"
        }
    }
}

private enum FrenchVoice: String {
    case woman
    case man

    var gender: AVSpeechSynthesisVoiceGender {
        switch self {
        case .woman: .female
        case .man: .male
        }
    }
}

private enum SpeechPace: String, CaseIterable, Identifiable {
    case fluent
    case intermediate
    case beginner

    var id: String { rawValue }
    var title: String {
        switch self {
        case .fluent: "Fluent"
        case .intermediate: "Intermediate"
        case .beginner: "Beginner"
        }
    }
    var description: String {
        switch self {
        case .fluent: "Natural conversation speed"
        case .intermediate: "A little slower and clearer"
        case .beginner: "Slow, with extra time to follow"
        }
    }
    var speedLabel: String {
        switch self {
        case .fluent: "FAST"
        case .intermediate: "MEDIUM"
        case .beginner: "SLOW"
        }
    }
    var rate: Float {
        switch self {
        case .fluent: 0.5
        case .intermediate: 0.42
        case .beginner: 0.32
        }
    }
}

private enum WordSet: String, CaseIterable, Identifiable {
    case verbs = "v"
    case nouns = "n"
    case time = "t"
    case all = "b"

    var id: String { rawValue }
    var title: String {
        switch self {
        case .verbs: "Verbs"
        case .nouns: "Nouns"
        case .time: "Time & Prepositions"
        case .all: "All"
        }
    }
    var heading: String {
        switch self {
        case .verbs: "Verbes en ‑ER"
        case .nouns: "Les noms"
        case .time: "Le temps et les prépositions"
        case .all: "Tout le vocabulaire"
        }
    }
}

private enum Direction: String, CaseIterable, Identifiable {
    case englishToFrench
    case frenchToEnglish

    var id: String { rawValue }
    var title: String { self == .englishToFrench ? "EN → FR" : "FR → EN" }
}

private struct Feedback {
    enum Tone {
        case correct
        case accent
        case incorrect

        func background(in palette: Palette) -> Color {
            switch self {
            case .correct: palette.goodBackground
            case .accent: palette.warningBackground
            case .incorrect: palette.badBackground
            }
        }

        func foreground(in palette: Palette) -> Color {
            switch self {
            case .correct: palette.good
            case .accent: palette.warning
            case .incorrect: palette.bad
            }
        }
    }

    let heading: String
    let tone: Tone
}

private struct Palette {
    let background: Color
    let card: Color
    let ink: Color
    let muted: Color
    let line: Color
    let accent: Color
    let accentInk: Color
    let good: Color
    let goodBackground: Color
    let warning: Color
    let warningBackground: Color
    let bad: Color
    let badBackground: Color

    init(isDark: Bool) {
        background = Color(hex: isDark ? 0x12141d : 0xf3f4f8)
        card = Color(hex: isDark ? 0x1b1e2b : 0xffffff)
        ink = Color(hex: isDark ? 0xe8eaf3 : 0x1b2033)
        muted = Color(hex: isDark ? 0x9aa1bd : 0x5d6480)
        line = Color(hex: isDark ? 0x2e3346 : 0xd9dcea)
        accent = Color(hex: isDark ? 0x8ea2ff : 0x2a4bd7)
        accentInk = Color(hex: isDark ? 0x0f1222 : 0xffffff)
        good = Color(hex: isDark ? 0x6fd39b : 0x1f7a4d)
        goodBackground = Color(hex: isDark ? 0x16301f : 0xe4f4ea)
        warning = Color(hex: isDark ? 0xf0b75a : 0x9a5b00)
        warningBackground = Color(hex: isDark ? 0x33270f : 0xfdf1dc)
        bad = Color(hex: isDark ? 0xff8a80 : 0xb3261e)
        badBackground = Color(hex: isDark ? 0x3a1a18 : 0xfbe5e3)
    }
}

private extension View {
    func cardSurface(_ palette: Palette) -> some View {
        self
            .padding(.horizontal, 22)
            .padding(.vertical, 28)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(palette.card)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.line, lineWidth: 1))
    }

    func settingsCard(_ palette: Palette) -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(palette.card)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(palette.line, lineWidth: 1))
    }
}

private extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 8) & 0xff) / 255,
            blue: Double(hex & 0xff) / 255,
            opacity: 1
        )
    }
}

private final class FrenchSpeaker: ObservableObject {
    private let synthesizer = AVSpeechSynthesizer()

    init() {
        // AVAudioSession doesn't exist on macOS.
        #if !os(macOS)
        // The default category is muted by the silent switch; playback is not.
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: .mixWithOthers)
        } catch {
            print("Could not set the audio category: \(error)")
        }
        #endif
    }

    func speak(_ phrase: String, gender: AVSpeechSynthesisVoiceGender, rate: Float) {
        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: phrase)
        utterance.voice = AVSpeechSynthesisVoice.speechVoices().first {
            $0.language == "fr-FR" && $0.gender == gender
        } ?? AVSpeechSynthesisVoice(language: "fr-FR")
        utterance.rate = rate
        synthesizer.speak(utterance)
    }
}

@MainActor
private final class SpeechInput: ObservableObject {
    @Published private(set) var isRecording = false
    @Published private(set) var isRequestingAccess = false
    @Published private(set) var isFinalizing = false
    @Published private(set) var errorMessage: String?

    private let audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var transcriptionHandler: ((String) -> Void)?
    private var recordingStartedHandler: (() -> Void)?
    private var shouldRecord = false
    private var hasInputTap = false
    private var finalizationTask: Task<Void, Never>?
#if !os(macOS)
    private var audioSessionConfigured = false
#endif

    func start(
        localeIdentifier: String,
        onRecordingStarted: @escaping () -> Void,
        onTranscription: @escaping (String) -> Void
    ) {
        guard !shouldRecord, !isFinalizing else { return }
        shouldRecord = true
        isRequestingAccess = true
        errorMessage = nil
        transcriptionHandler = onTranscription
        recordingStartedHandler = onRecordingStarted

        switch SFSpeechRecognizer.authorizationStatus() {
        case .authorized:
            requestMicrophoneAccess(localeIdentifier: localeIdentifier)
        case .notDetermined:
            SFSpeechRecognizer.requestAuthorization { [weak self] status in
                Task { @MainActor [weak self] in
                    guard let self, self.shouldRecord else { return }
                    guard status == .authorized else {
                        self.fail("Speech recognition permission was not granted.")
                        return
                    }
                    self.requestMicrophoneAccess(localeIdentifier: localeIdentifier)
                }
            }
        case .denied:
            fail("Speech recognition is disabled. Enable it in Settings to use speech answers.")
        case .restricted:
            fail("Speech recognition is restricted on this device.")
        @unknown default:
            fail("Speech recognition is unavailable.")
        }
    }

    func stop() {
        guard shouldRecord || isRecording else { return }
        shouldRecord = false
        isRequestingAccess = false
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        removeInputTap()
        recognitionRequest?.endAudio()
        if !isRecording {
            recordingStartedHandler = nil
            transcriptionHandler = nil
        }
        isRecording = false
        isFinalizing = recognitionTask != nil
        restoreAudioSession()
        if isFinalizing {
            finalizationTask?.cancel()
            finalizationTask = Task { [weak self] in
                try? await Task.sleep(for: .seconds(10))
                guard !Task.isCancelled else { return }
                self?.finishRecognition(cancelTask: true)
            }
        }
    }

    func cancel() {
        shouldRecord = false
        isRequestingAccess = false
        recognitionRequest?.endAudio()
        finishRecognition(cancelTask: true)
    }

    private func requestMicrophoneAccess(localeIdentifier: String) {
        AVAudioApplication.requestRecordPermission { [weak self] granted in
            Task { @MainActor [weak self] in
                guard let self, self.shouldRecord else { return }
                guard granted else {
                    self.fail("Microphone access was denied. Enable it in Settings to use speech answers.")
                    return
                }
                self.beginRecording(localeIdentifier: localeIdentifier)
            }
        }
    }

    private func beginRecording(localeIdentifier: String) {
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: localeIdentifier)) else {
            fail("Speech recognition does not support \(localeIdentifier).")
            return
        }
        guard recognizer.isAvailable else {
            fail("Speech recognition is temporarily unavailable.")
            return
        }

        do {
#if !os(macOS)
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .duckOthers])
            audioSessionConfigured = true
            try session.setActive(true)
#endif

            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            request.taskHint = .dictation
            recognitionRequest = request

            let inputNode = audioEngine.inputNode
            let format = inputNode.outputFormat(forBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 1_024, format: format) { [weak request] buffer, _ in
                request?.append(buffer)
            }
            hasInputTap = true

            recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    if let result {
                        self.transcriptionHandler?(result.bestTranscription.formattedString)
                    }
                    if let error {
                        if self.shouldRecord {
                            self.errorMessage = error.localizedDescription
                        }
                        self.finishRecognition(cancelTask: false)
                    } else if result?.isFinal == true {
                        self.finishRecognition(cancelTask: false)
                    }
                }
            }

            audioEngine.prepare()
            try audioEngine.start()
            isRequestingAccess = false
            isRecording = true
            recordingStartedHandler?()
            recordingStartedHandler = nil
        } catch {
            fail("Could not start speech input: \(error.localizedDescription)")
        }
    }

    private func fail(_ message: String) {
        shouldRecord = false
        errorMessage = message
        finishRecognition(cancelTask: true)
    }

    private func finishRecognition(cancelTask: Bool) {
        finalizationTask?.cancel()
        finalizationTask = nil
        shouldRecord = false
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        removeInputTap()
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        if cancelTask {
            recognitionTask?.cancel()
        }
        recognitionTask = nil
        transcriptionHandler = nil
        recordingStartedHandler = nil
        isRecording = false
        isRequestingAccess = false
        isFinalizing = false
        restoreAudioSession()
    }

    private func removeInputTap() {
        guard hasInputTap else { return }
        audioEngine.inputNode.removeTap(onBus: 0)
        hasInputTap = false
    }

    private func restoreAudioSession() {
#if !os(macOS)
        guard audioSessionConfigured else { return }
        do {
            try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: .mixWithOthers)
            audioSessionConfigured = false
        } catch {
            errorMessage = "Could not restore audio settings: \(error.localizedDescription)"
        }
#endif
    }
}
