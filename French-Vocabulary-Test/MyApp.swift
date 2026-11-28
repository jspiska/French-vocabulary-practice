import SwiftUI

@main struct MyApp: App {
    @State private var showLaunchScreen = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                if showLaunchScreen {
                    LaunchSplashScreen()
                        .transition(.opacity)
                } else {
                    ContentView()
                        .transition(.opacity)
                }
            }
            .task {
                try? await Task.sleep(for: .seconds(1.8))
                withAnimation(.easeOut(duration: 0.55)) {
                    showLaunchScreen = false
                }
            }
        }
    }
}

private struct LaunchSplashScreen: View {
    @Environment(\.colorScheme) private var colorScheme

    private var background: Color { color(light: 0xf3f4f8, dark: 0x12141d) }
    private var ink: Color { color(light: 0x1b2033, dark: 0xe8eaf3) }
    private var muted: Color { color(light: 0x5d6480, dark: 0x9aa1bd) }
    private var accent: Color { color(light: 0x2a4bd7, dark: 0x8ea2ff) }
    private var accentInk: Color { color(light: 0xffffff, dark: 0x0f1222) }

    private func color(light: UInt32, dark: UInt32) -> Color {
        let value = colorScheme == .dark ? dark : light
        return Color(
            .sRGB,
            red: Double((value >> 16) & 0xff) / 255,
            green: Double((value >> 8) & 0xff) / 255,
            blue: Double(value & 0xff) / 255,
            opacity: 1
        )
    }

    var body: some View {
        ZStack {
            background

            VStack(spacing: 0) {
                Spacer()

                ZStack {
                    Circle()
                        .stroke(accent.opacity(0.16), lineWidth: 1)
                        .frame(width: 190, height: 190)
                    Circle()
                        .stroke(accent.opacity(0.10), lineWidth: 1)
                        .frame(width: 230, height: 230)

                    VStack(spacing: 14) {
                        Image(systemName: "character.book.closed.fill")
                            .font(.system(size: 31, weight: .semibold))
                            .foregroundStyle(accentInk)
                            .frame(width: 72, height: 72)
                            .background(accent)
                            .clipShape(RoundedRectangle(cornerRadius: 22))

                        VStack(spacing: 5) {
                            Text("FRENCH")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .tracking(5)
                                .foregroundStyle(muted)
                            Text("Vocabulaire")
                                .font(.system(size: 38, weight: .semibold, design: .serif))
                                .foregroundStyle(ink)
                        }
                    }
                }

                Spacer()

                VStack(spacing: 8) {
                    HStack(spacing: 7) {
                        Text("bonjour")
                        Circle().fill(accent).frame(width: 4, height: 4)
                        Text("pratique")
                        Circle().fill(accent).frame(width: 4, height: 4)
                        Text("progrès")
                    }
                    .font(.system(size: 12, weight: .medium, design: .serif))
                    .foregroundStyle(muted)

                    ProgressView()
                        .tint(accent)
                        .scaleEffect(0.78)
                }
                .padding(.bottom, 46)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
    }
}
