import SwiftUI

// MARK: - Tutorial Step Model
private struct TutorialStep {
    let index: Int
    let headline: String
    let body: String
    let symbol: String
    let symbolColor: Color
    let accentColor: Color
    let detail: String
}

private let tutorialSteps: [TutorialStep] = [
    TutorialStep(
        index: 0,
        headline: "Add your land",
        body: "Tell us your land area and what type it is — cropland, forest, wetland, or more.",
        symbol: "square.on.square.dashed",
        symbolColor: Color(hex: "#6FAE7A"),
        accentColor: Color(hex: "#3A5C40"),
        detail: "Works fully offline. No internet needed."
    ),
    TutorialStep(
        index: 1,
        headline: "Select your practice",
        body: "Choose your farming or land management approach. No-till, organic, agroforestry — each practice affects sequestration.",
        symbol: "leaf.circle",
        symbolColor: Color(hex: "#4E7C57"),
        accentColor: Color(hex: "#2E4A2E"),
        detail: "Based on IPCC Tier-1 scientific defaults."
    ),
    TutorialStep(
        index: 2,
        headline: "See your potential",
        body: "Instantly see how many carbon credits your land can generate — and what they are worth in rupees.",
        symbol: "chart.line.uptrend.xyaxis.circle",
        symbolColor: Color(hex: "#C4A44A"),
        accentColor: Color(hex: "#8A6A20"),
        detail: "Gold Standard, Verra VCS & community pricing."
    ),
    TutorialStep(
        index: 3,
        headline: "Save & track",
        body: "Save your project to the dashboard. Compare multiple parcels, revisit estimates anytime — all offline.",
        symbol: "folder.badge.plus",
        symbolColor: Color(hex: "#5A8A6A"),
        accentColor: Color(hex: "#1E3A2A"),
        detail: "Your data lives on your device. Private & secure."
    )
]

// MARK: - Tutorial View
struct TutorialView: View {
    let onComplete: () -> Void

    @State private var currentStep = 0
    @State private var appear      = false
    @State private var contentID   = UUID()   // force re-render on step change

    private let totalSteps = tutorialSteps.count
    private var step: TutorialStep { tutorialSteps[currentStep] }

    var body: some View {
        ZStack {
            // Background — transitions subtly per step
            step.accentColor
                .opacity(0.95)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.5), value: currentStep)

            // Radial glow behind symbol
            RadialGradient(
                colors: [step.symbolColor.opacity(0.18), .clear],
                center: .center,
                startRadius: 60,
                endRadius: 320
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.5), value: currentStep)

            // Subtle grid texture lines
            GridLines()

            VStack(spacing: 0) {
                // Top bar: skip + step count
                HStack {
                    Button("Skip") {
                        onComplete()
                    }
                    .font(CarboneFont.body(14))
                    .foregroundColor(.white.opacity(0.45))

                    Spacer()

                    Text("\(currentStep + 1) of \(totalSteps)")
                        .font(CarboneFont.label(12))
                        .foregroundColor(.white.opacity(0.4))
                }
                .padding(.horizontal, 28)
                .padding(.top, 60)

                Spacer()

                // Symbol illustration
                ZStack {
                    // Outer ring
                    Circle()
                        .stroke(step.symbolColor.opacity(0.2), lineWidth: 1)
                        .frame(width: 180, height: 180)
                        .scaleEffect(appear ? 1 : 0.6)
                        .opacity(appear ? 1 : 0)

                    // Inner filled circle
                    Circle()
                        .fill(step.symbolColor.opacity(0.12))
                        .frame(width: 140, height: 140)
                        .scaleEffect(appear ? 1 : 0.5)
                        .opacity(appear ? 1 : 0)

                    // Symbol
                    Image(systemName: step.symbol)
                        .font(.system(size: 52, weight: .light))
                        .foregroundColor(step.symbolColor)
                        .scaleEffect(appear ? 1 : 0.4)
                        .opacity(appear ? 1 : 0)

                    // Step number badge
                    Text("\(currentStep + 1)")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(step.accentColor)
                        .padding(6)
                        .background(step.symbolColor.opacity(0.9))
                        .clipShape(Circle())
                        .offset(x: 52, y: -52)
                        .scaleEffect(appear ? 1 : 0)
                        .opacity(appear ? 1 : 0)
                }
                .animation(.spring(response: 0.6, dampingFraction: 0.72), value: appear)
                .animation(.spring(response: 0.55, dampingFraction: 0.7), value: currentStep)
                .id(contentID)

                Spacer().frame(height: 48)

                // Text content
                VStack(alignment: .leading, spacing: 16) {
                    Text(step.headline)
                        .font(.system(size: 34, weight: .bold, design: .serif))
                        .foregroundColor(.white)
                        .id("headline-\(currentStep)")
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))

                    Text(step.body)
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .lineSpacing(5)
                        .id("body-\(currentStep)")
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))

                    // Detail pill
                    HStack(spacing: 8) {
                        Image(systemName: "info.circle")
                            .font(.system(size: 12))
                        Text(step.detail)
                            .font(CarboneFont.label(12))
                    }
                    .foregroundColor(step.symbolColor)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(step.symbolColor.opacity(0.12))
                    .cornerRadius(20)
                    .id("detail-\(currentStep)")
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 28)
                .animation(.spring(response: 0.45, dampingFraction: 0.82), value: currentStep)

                Spacer()

                // Progress dots
                HStack(spacing: 8) {
                    ForEach(0..<totalSteps, id: \.self) { i in
                        Capsule()
                            .fill(i == currentStep ? .white : .white.opacity(0.2))
                            .frame(width: i == currentStep ? 22 : 6, height: 6)
                            .animation(.spring(response: 0.3), value: currentStep)
                    }
                }
                .padding(.bottom, 28)

                // CTA button
                Button {
                    if currentStep < totalSteps - 1 {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                            currentStep += 1
                            appear = false
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.72)) {
                                appear = true
                            }
                        }
                    } else {
                        onComplete()
                    }
                } label: {
                    HStack(spacing: 10) {
                        Text(currentStep < totalSteps - 1 ? "Next" : "Start Estimating")
                            .font(CarboneFont.subheading(16))
                        Image(systemName: currentStep < totalSteps - 1 ? "arrow.right" : "leaf.fill")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundColor(step.accentColor)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(.white)
                    .cornerRadius(14)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 52)
                .animation(.easeOut(duration: 0.2), value: currentStep)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.72).delay(0.1)) {
                appear = true
            }
        }
    }
}

// MARK: - Subtle Grid Lines Background
private struct GridLines: View {
    var body: some View {
        GeometryReader { geo in
            let spacing: CGFloat = 52
            let cols = Int(geo.size.width / spacing) + 1
            let rows = Int(geo.size.height / spacing) + 1

            ZStack {
                // Vertical
                ForEach(0..<cols, id: \.self) { col in
                    Rectangle()
                        .fill(Color.white.opacity(0.03))
                        .frame(width: 1)
                        .frame(maxHeight: .infinity)
                        .offset(x: CGFloat(col) * spacing - geo.size.width / 2)
                }
                // Horizontal
                ForEach(0..<rows, id: \.self) { row in
                    Rectangle()
                        .fill(Color.white.opacity(0.03))
                        .frame(height: 1)
                        .frame(maxWidth: .infinity)
                        .offset(y: CGFloat(row) * spacing - geo.size.height / 2)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
    }
}
