import SwiftUI

// MARK: - Particle model
private struct Particle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var opacity: Double
    var speed: Double
    var drift: CGFloat
}

// MARK: - Cinematic Splash View
struct SplashView: View {
    let onFinish: () -> Void

    @State private var particles: [Particle] = []
    @State private var particleOffsets: [UUID: CGSize] = [:]
    @State private var particleOpacities: [UUID: Double] = [:]

    @State private var bgOpacity     = 0.0
    @State private var ringScale1    = 0.4
    @State private var ringScale2    = 0.6
    @State private var ringOpacity1  = 0.0
    @State private var ringOpacity2  = 0.0
    @State private var logoScale     = 0.75
    @State private var logoOpacity   = 0.0
    @State private var shimmerOffset: CGFloat = -200
    @State private var taglineOpacity = 0.0
    @State private var taglineOffset: CGFloat = 14
    @State private var subOpacity    = 0.0
    @State private var exitOpacity   = 1.0

    // Screen dimensions via GeometryReader passed in
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // ── Deep forest background ──
                Color(hex: "#0D1F0E")
                    .ignoresSafeArea()
                    .opacity(bgOpacity)

                // Radial glow center
                RadialGradient(
                    colors: [
                        Color(hex: "#1E4020").opacity(0.55),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: 30,
                    endRadius: geo.size.width * 0.75
                )
                .ignoresSafeArea()
                .opacity(bgOpacity)

                // ── Floating particles ──
                ForEach(particles) { p in
                    Circle()
                        .fill(Color.white)
                        .frame(width: p.size, height: p.size)
                        .opacity(particleOpacities[p.id] ?? p.opacity)
                        .position(
                            x: p.x + (particleOffsets[p.id]?.width ?? 0),
                            y: p.y + (particleOffsets[p.id]?.height ?? 0)
                        )
                }

                // ── Expanding rings ──
                Circle()
                    .stroke(CarboneTheme.leafGreen.opacity(0.18), lineWidth: 1)
                    .frame(width: 260, height: 260)
                    .scaleEffect(ringScale1)
                    .opacity(ringOpacity1)

                Circle()
                    .stroke(CarboneTheme.leafGreen.opacity(0.10), lineWidth: 1)
                    .frame(width: 380, height: 380)
                    .scaleEffect(ringScale2)
                    .opacity(ringOpacity2)

                // ── Logo cluster ──
                VStack(spacing: 0) {
                    Spacer()

                    // Glyph mark
                    ZStack {
                        Circle()
                            .fill(CarboneTheme.leafGreen.opacity(0.12))
                            .frame(width: 86, height: 86)
                        Circle()
                            .stroke(CarboneTheme.leafGreen.opacity(0.25), lineWidth: 1)
                            .frame(width: 86, height: 86)
                        Text("✦")
                            .font(.system(size: 32))
                            .foregroundColor(CarboneTheme.mintAccent)
                    }
                    .padding(.bottom, 22)

                    // Brand name with shimmer overlay
                    ZStack {
                        Text("CARBONE")
                            .font(.system(size: 46, weight: .bold, design: .serif))
                            .tracking(10)
                            .foregroundColor(Color(hex: "#E8F0E8"))

                        // Shimmer sweep
                        LinearGradient(
                            colors: [
                                .clear,
                                Color.white.opacity(0.4),
                                .clear
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: 60)
                        .blur(radius: 6)
                        .offset(x: shimmerOffset)
                        .mask(
                            Text("CARBONE")
                                .font(.system(size: 46, weight: .bold, design: .serif))
                                .tracking(10)
                        )
                    }

                    // Tagline
                    Text("Where Carbon Meets Sustainable Growth")
                        .font(.system(size: 13, weight: .light, design: .serif))
                        .tracking(1.5)
                        .foregroundColor(Color(hex: "#8BAE8B"))
                        .offset(y: taglineOffset)
                        .opacity(taglineOpacity)
                        .padding(.top, 12)

                    // Sub-tagline
                    Text("Estimate · Visualize · Act")
                        .font(CarboneFont.label(11))
                        .tracking(3)
                        .foregroundColor(Color(hex: "#5A7A5A"))
                        .opacity(subOpacity)
                        .padding(.top, 8)

                    Spacer()

                    // Bottom attribution
                    Text("Offline-first · Scientific · Free")
                        .font(CarboneFont.label(10))
                        .tracking(2)
                        .foregroundColor(Color(hex: "#3A5A3A"))
                        .opacity(subOpacity)
                        .padding(.bottom, 48)
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)
            }
            .opacity(exitOpacity)
            .onAppear {
                spawnParticles(in: geo.size)
                runSequence(in: geo.size)
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
    }

    // MARK: - Animation Sequence
    private func runSequence(in size: CGSize) {
        // 1. Background fades in
        withAnimation(.easeIn(duration: 0.6)) {
            bgOpacity = 1.0
        }

        // 2. Rings expand
        withAnimation(.easeOut(duration: 1.8).delay(0.2)) {
            ringScale1 = 1.0
            ringOpacity1 = 1.0
        }
        withAnimation(.easeOut(duration: 2.4).delay(0.3)) {
            ringScale2 = 1.0
            ringOpacity2 = 1.0
        }

        // 3. Logo scale + fade
        withAnimation(.spring(response: 1.0, dampingFraction: 0.7).delay(0.5)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }

        // 4. Shimmer sweep
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
            withAnimation(.easeInOut(duration: 0.9)) {
                shimmerOffset = 260
            }
        }

        // 5. Tagline slides up
        withAnimation(.easeOut(duration: 0.7).delay(1.2)) {
            taglineOpacity = 1.0
            taglineOffset  = 0
        }

        // 6. Sub lines
        withAnimation(.easeOut(duration: 0.6).delay(1.7)) {
            subOpacity = 1.0
        }

        // 7. Particles animate upward
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            animateParticles(in: size)
        }

        // 8. Exit → call onFinish after ~3.4 s
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.4) {
            withAnimation(.easeIn(duration: 0.55)) {
                exitOpacity = 0.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                onFinish()
            }
        }
    }

    // MARK: - Particles
    private func spawnParticles(in size: CGSize) {
        particles = (0..<28).map { _ in
            Particle(
                x: CGFloat.random(in: 20...(size.width - 20)),
                y: CGFloat.random(in: size.height * 0.3...size.height),
                size: CGFloat.random(in: 1.5...4.0),
                opacity: Double.random(in: 0.2...0.6),
                speed: Double.random(in: 1.8...3.6),
                drift: CGFloat.random(in: -18...18)
            )
        }
        // init offset + opacity dicts
        for p in particles {
            particleOffsets[p.id] = .zero
            particleOpacities[p.id] = 0
        }
    }

    private func animateParticles(in size: CGSize) {
        for p in particles {
            let delay = Double.random(in: 0...1.4)
            // Fade in
            withAnimation(.easeIn(duration: 0.6).delay(delay)) {
                particleOpacities[p.id] = p.opacity
            }
            // Float upward + drift
            withAnimation(.easeInOut(duration: p.speed).delay(delay).repeatForever(autoreverses: false)) {
                particleOffsets[p.id] = CGSize(
                    width: p.drift,
                    height: -(CGFloat.random(in: 120...300))
                )
            }
            // Fade out near the top
            withAnimation(.easeOut(duration: 0.8).delay(delay + p.speed * 0.65)) {
                particleOpacities[p.id] = 0
            }
        }
    }
}
