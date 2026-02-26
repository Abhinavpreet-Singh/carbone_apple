import SwiftUI

struct LandingView: View {
    @Binding var isOnboarded: Bool
    @State private var appear = false
    @State private var taglineAppear = false
    @State private var ctaAppear = false
    @State private var floatPhase: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Background gradient — deep forest
            CarboneTheme.heroGradient
                .ignoresSafeArea()
            
            // Subtle radial glow
            RadialGradient(
                colors: [CarboneTheme.leafGreen.opacity(0.18), .clear],
                center: .center,
                startRadius: 80,
                endRadius: 400
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer()
                
                // MARK: Logo mark
                ZStack {
                    Circle()
                        .fill(CarboneTheme.leafGreen.opacity(0.15))
                        .frame(width: 100, height: 100)
                    Circle()
                        .stroke(CarboneTheme.leafGreen.opacity(0.3), lineWidth: 1.5)
                        .frame(width: 100, height: 100)
                    Text("✦")
                        .font(.system(size: 38))
                }
                .scaleEffect(appear ? 1 : 0.6)
                .opacity(appear ? 1 : 0)
                .offset(y: appear ? floor(sin(floatPhase) * 6) : 0)
                .animation(.easeOut(duration: 0.7), value: appear)
                .padding(.bottom, 28)
                
                // MARK: Brand name
                Text("CARBONE")
                    .font(.system(size: 42, weight: .bold, design: .serif))
                    .tracking(8)
                    .foregroundColor(CarboneTheme.textOnDark)
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 20)
                    .animation(.easeOut(duration: 0.9).delay(0.1), value: appear)
                
                Text("Carbon meets sustainable growth")
                    .font(CarboneFont.body(15))
                    .tracking(2)
                    .foregroundColor(CarboneTheme.textOnDarkSub)
                    .opacity(taglineAppear ? 1 : 0)
                    .offset(y: taglineAppear ? 0 : 12)
                    .animation(.easeOut(duration: 0.8), value: taglineAppear)
                    .padding(.top, 8)
                
                Spacer()
                
                // MARK: Feature Pills
                HStack(spacing: 12) {
                    FeaturePill(icon: "wifi.slash", label: "Offline First")
                    FeaturePill(icon: "leaf.fill", label: "Carbon Calc")
                    FeaturePill(icon: "chart.bar.fill", label: "Revenue Est.")
                }
                .opacity(ctaAppear ? 1 : 0)
                .offset(y: ctaAppear ? 0 : 20)
                .animation(.easeOut(duration: 0.7).delay(0.1), value: ctaAppear)
                .padding(.bottom, 32)
                
                // MARK: CTA
                Button {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                        isOnboarded = true
                    }
                } label: {
                    HStack(spacing: 10) {
                        Text("Get Started")
                            .font(CarboneFont.subheading(17))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(CarboneTheme.forestDark)
                    .padding(.horizontal, 36)
                    .padding(.vertical, 16)
                    .background(CarboneTheme.cream)
                    .cornerRadius(30)
                    .shadow(color: Color.black.opacity(0.25), radius: 12, y: 5)
                }
                .opacity(ctaAppear ? 1 : 0)
                .scaleEffect(ctaAppear ? 1 : 0.85)
                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.2), value: ctaAppear)
                
                // Tagline at the very bottom
                Text("Estimate · Visualize · Act")
                    .font(CarboneFont.label(12))
                    .tracking(3)
                    .foregroundColor(CarboneTheme.textOnDarkSub.opacity(0.6))
                    .padding(.top, 20)
                    .opacity(ctaAppear ? 1 : 0)
                    .animation(.easeOut(duration: 0.5).delay(0.4), value: ctaAppear)
                
                Spacer().frame(height: 60)
            }
            .padding(.horizontal, 32)
        }
        .onAppear {
            appear = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { taglineAppear = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { ctaAppear = true }
            withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                floatPhase = .pi
            }
        }
    }
}

// MARK: - Feature Pill
private struct FeaturePill: View {
    let icon: String
    let label: String
    
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.caption2)
            Text(label)
                .font(CarboneFont.label(11))
        }
        .foregroundColor(CarboneTheme.textOnDark.opacity(0.8))
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(CarboneTheme.leafGreen.opacity(0.2))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(CarboneTheme.leafGreen.opacity(0.35), lineWidth: 1)
        )
    }
}
