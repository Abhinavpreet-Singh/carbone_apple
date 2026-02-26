import SwiftUI

// MARK: - Cinematic Splash View (clean, minimal)
struct SplashView: View {
    let onFinish: () -> Void

    @State private var bgOpacity:       Double = 0
    @State private var iconScale:       Double = 0.7
    @State private var iconOpacity:     Double = 0
    @State private var logoOpacity:     Double = 0
    @State private var logoOffset:      CGFloat = 12
    @State private var shimmerOffset:   CGFloat = -300
    @State private var taglineOpacity:  Double = 0
    @State private var taglineOffset:   CGFloat = 10
    @State private var subOpacity:      Double = 0
    @State private var exitOpacity:     Double = 1

    var body: some View {
        ZStack {
            // Deep forest background
            LinearGradient(
                colors: [Color(hex: "#0B1A0C"), Color(hex: "#152918")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .opacity(bgOpacity)

            VStack(spacing: 0) {
                Spacer()

                // Leaf icon — clean, no ring
                Image(systemName: "leaf.fill")
                    .font(.system(size: 38, weight: .light))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [CarboneTheme.mintAccent, CarboneTheme.leafGreen],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .scaleEffect(iconScale)
                    .opacity(iconOpacity)
                    .padding(.bottom, 20)

                // CARBONE wordmark with shimmer
                ZStack {
                    Text("CARBONE")
                        .font(.system(size: 44, weight: .bold, design: .serif))
                        .tracking(10)
                        .foregroundColor(Color(hex: "#DDE8DD"))

                    // Shimmer sweep
                    LinearGradient(
                        colors: [.clear, Color.white.opacity(0.35), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: 70)
                    .blur(radius: 5)
                    .offset(x: shimmerOffset)
                    .mask(
                        Text("CARBONE")
                            .font(.system(size: 44, weight: .bold, design: .serif))
                            .tracking(10)
                    )
                }
                .opacity(logoOpacity)
                .offset(y: logoOffset)

                // Tagline
                Text("Where Carbon Meets Sustainable Growth")
                    .font(.system(size: 13, weight: .light, design: .serif))
                    .tracking(1.2)
                    .foregroundColor(Color(hex: "#7BA07B"))
                    .opacity(taglineOpacity)
                    .offset(y: taglineOffset)
                    .padding(.top, 14)

                // Sub-label
                Text("Estimate · Visualize · Act")
                    .font(CarboneFont.label(11))
                    .tracking(3)
                    .foregroundColor(Color(hex: "#4E7050"))
                    .opacity(subOpacity)
                    .padding(.top, 8)

                Spacer()

                // Bottom caption
                Text("Offline-first  ·  Scientific  ·  Free")
                    .font(CarboneFont.label(10))
                    .tracking(2)
                    .foregroundColor(Color(hex: "#3A5A3A"))
                    .opacity(subOpacity)
                    .padding(.bottom, 50)
            }
        }
        .opacity(exitOpacity)
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
        .onAppear { runSequence() }
    }

    private func runSequence() {
        // 1. Background
        withAnimation(.easeIn(duration: 0.5)) { bgOpacity = 1 }

        // 2. Leaf icon
        withAnimation(.spring(response: 0.8, dampingFraction: 0.65).delay(0.3)) {
            iconScale = 1; iconOpacity = 1
        }

        // 3. Logo text
        withAnimation(.easeOut(duration: 0.7).delay(0.7)) {
            logoOpacity = 1; logoOffset = 0
        }

        // 4. Shimmer
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
            withAnimation(.easeInOut(duration: 1.0)) { shimmerOffset = 300 }
        }

        // 5. Tagline
        withAnimation(.easeOut(duration: 0.6).delay(1.3)) {
            taglineOpacity = 1; taglineOffset = 0
        }

        // 6. Sub text
        withAnimation(.easeOut(duration: 0.5).delay(1.7)) { subOpacity = 1 }

        // 7. Exit
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
            withAnimation(.easeIn(duration: 0.5)) { exitOpacity = 0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) { onFinish() }
        }
    }
}
