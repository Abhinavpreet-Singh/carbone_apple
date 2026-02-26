import SwiftUI

// MARK: - User Role
enum UserRole: String, CaseIterable, Identifiable {
    case farmer      = "Farmer"
    case ngo         = "NGO / Community"
    case researcher  = "Researcher"
    case student     = "Student"
    case landowner   = "Land Owner"

    var id: String { rawValue }
    var sfSymbol: String {
        switch self {
        case .farmer:     return "leaf.fill"
        case .ngo:        return "person.3.fill"
        case .researcher: return "chart.line.uptrend.xyaxis"
        case .student:    return "book.closed.fill"
        case .landowner:  return "square.split.bottomrightquarter.fill"
        }
    }
    var tagline: String {
        switch self {
        case .farmer:     return "Calculate credits from your fields"
        case .ngo:        return "Empower communities with carbon data"
        case .researcher: return "Analyse sequestration potential"
        case .student:    return "Learn & explore carbon markets"
        case .landowner:  return "Understand your land's true value"
        }
    }
}

// MARK: - Onboarding View
struct OnboardingView: View {
    let onComplete: (String, UserRole) -> Void

    @State private var step: Int = 0
    @State private var username: String = ""
    @State private var selectedRole: UserRole? = nil
    @State private var appear = false
    @State private var fieldFocused = false
    @FocusState private var isFocused: Bool

    private var canAdvanceStep0: Bool { username.trimmingCharacters(in: .whitespaces).count >= 2 }
    private var canFinish: Bool { selectedRole != nil }

    var body: some View {
        ZStack {
            CarboneTheme.forestDark
                .ignoresSafeArea()

            RadialGradient(
                colors: [CarboneTheme.leafGreen.opacity(0.12), .clear],
                center: .bottom,
                startRadius: 40,
                endRadius: 500
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Progress dots
                HStack(spacing: 8) {
                    ForEach(0..<2) { i in
                        Capsule()
                            .fill(i == step ? CarboneTheme.mintAccent : CarboneTheme.leafGreen.opacity(0.25))
                            .frame(width: i == step ? 24 : 8, height: 6)
                            .animation(.spring(response: 0.4), value: step)
                    }
                }
                .padding(.top, 64)

                Spacer()

                if step == 0 {
                    // ── Step 0: Name ──
                    NameStep(
                        username: $username,
                        isFocused: $isFocused,
                        appear: appear
                    )
                    .transition(.asymmetric(
                        insertion: .move(edge: .leading).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
                } else {
                    // ── Step 1: Role ──
                    RoleStep(
                        username: username,
                        selectedRole: $selectedRole,
                        appear: appear
                    )
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .trailing).combined(with: .opacity)
                    ))
                }

                Spacer()

                // CTA Button
                VStack(spacing: 14) {
                    Button {
                        isFocused = false
                        if step == 0 {
                            withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
                                step = 1
                            }
                        } else {
                            if let role = selectedRole {
                                onComplete(username.trimmingCharacters(in: .whitespaces), role)
                            }
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Text(step == 0 ? "Continue" : "Enter the Field")
                                .font(CarboneFont.subheading(17))
                            Image(systemName: step == 0 ? "arrow.right" : "leaf.fill")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundColor(CarboneTheme.forestDark)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            (step == 0 ? canAdvanceStep0 : canFinish)
                                ? CarboneTheme.cream
                                : CarboneTheme.cream.opacity(0.35)
                        )
                        .cornerRadius(16)
                        .animation(.easeOut(duration: 0.2), value: canAdvanceStep0)
                    }
                    .disabled(step == 0 ? !canAdvanceStep0 : !canFinish)

                    if step == 1 {
                        Button {
                            withAnimation(.spring(response: 0.4)) { step = 0 }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "chevron.left")
                                    .font(.caption)
                                Text("Back")
                            }
                            .font(CarboneFont.body(14))
                            .foregroundColor(CarboneTheme.textOnDarkSub)
                        }
                    }
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 52)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) { appear = true }
        }
    }
}

// MARK: - Step 0: Name
private struct NameStep: View {
    @Binding var username: String
    var isFocused: FocusState<Bool>.Binding
    let appear: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Welcome to")
                    .font(CarboneFont.body(16))
                    .foregroundColor(CarboneTheme.textOnDarkSub)
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 12)
                    .animation(.easeOut(duration: 0.5).delay(0.05), value: appear)

                Text("CARBONE")
                    .font(.system(size: 42, weight: .bold, design: .serif))
                    .tracking(6)
                    .foregroundColor(.white)
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 14)
                    .animation(.easeOut(duration: 0.6).delay(0.1), value: appear)

                Text("What should we call you?")
                    .font(CarboneFont.subheading(17))
                    .foregroundColor(CarboneTheme.textOnDarkSub)
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 10)
                    .animation(.easeOut(duration: 0.5).delay(0.2), value: appear)
            }

            // Name field
            VStack(alignment: .leading, spacing: 8) {
                TextField("", text: $username, prompt: Text("Your name or village name")
                    .foregroundColor(CarboneTheme.textOnDarkSub.opacity(0.4)))
                    .font(CarboneFont.heading(20))
                    .foregroundColor(.white)
                    .focused(isFocused)
                    .autocorrectionDisabled()
                    .padding(.vertical, 16)
                    .padding(.horizontal, 18)
                    .background(CarboneTheme.forestLight.opacity(0.25))
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(
                                username.isEmpty
                                    ? CarboneTheme.leafGreen.opacity(0.2)
                                    : CarboneTheme.mintAccent.opacity(0.5),
                                lineWidth: 1.5
                            )
                    )

                if username.count > 0 && username.count < 2 {
                    Text("At least 2 characters")
                        .font(CarboneFont.label(11))
                        .foregroundColor(CarboneTheme.danger.opacity(0.8))
                }
            }
            .opacity(appear ? 1 : 0)
            .offset(y: appear ? 0 : 14)
            .animation(.easeOut(duration: 0.5).delay(0.3), value: appear)
        }
        .padding(.horizontal, 28)
        .onAppear { isFocused.wrappedValue = true }
    }
}

// MARK: - Step 1: Role Picker
private struct RoleStep: View {
    let username: String
    @Binding var selectedRole: UserRole?
    let appear: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Hello, \(username)")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .tracking(0.5)
                    .foregroundColor(CarboneTheme.mintAccent.opacity(0.85))

                Text("I am a...")
                    .font(.system(size: 36, weight: .bold, design: .serif))
                    .foregroundColor(.white)

                Text("Helps us personalise your experience.")
                    .font(CarboneFont.body(14))
                    .foregroundColor(CarboneTheme.textOnDarkSub)
            }
            .padding(.horizontal, 28)

            // Role list
            VStack(spacing: 10) {
                ForEach(UserRole.allCases) { role in
                    RoleRow(
                        role: role,
                        isSelected: selectedRole == role
                    ) {
                        withAnimation(.spring(response: 0.28)) {
                            selectedRole = role
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Role Row
private struct RoleRow: View {
    let role: UserRole
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(isSelected
                              ? CarboneTheme.mintAccent.opacity(0.15)
                              : CarboneTheme.forestMid.opacity(0.4))
                        .frame(width: 40, height: 40)
                    Image(systemName: role.sfSymbol)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(isSelected
                                         ? CarboneTheme.mintAccent
                                         : CarboneTheme.textOnDarkSub.opacity(0.5))
                }

                // Labels
                VStack(alignment: .leading, spacing: 2) {
                    Text(role.rawValue)
                        .font(CarboneFont.subheading(15))
                        .foregroundColor(isSelected ? .white : CarboneTheme.textOnDarkSub)
                    Text(role.tagline)
                        .font(CarboneFont.label(12))
                        .foregroundColor(isSelected
                                         ? CarboneTheme.textOnDarkSub
                                         : CarboneTheme.textOnDarkSub.opacity(0.4))
                }

                Spacer()

                // Radio
                ZStack {
                    Circle()
                        .stroke(
                            isSelected
                                ? CarboneTheme.mintAccent.opacity(0.6)
                                : CarboneTheme.textOnDarkSub.opacity(0.2),
                            lineWidth: 1.5
                        )
                        .frame(width: 20, height: 20)
                    if isSelected {
                        Circle()
                            .fill(CarboneTheme.mintAccent)
                            .frame(width: 10, height: 10)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
            .background(
                RoundedRectangle(cornerRadius: 13)
                    .fill(isSelected
                          ? CarboneTheme.forestLight.opacity(0.3)
                          : CarboneTheme.forestMid.opacity(0.2))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 13)
                    .stroke(
                        isSelected
                            ? CarboneTheme.mintAccent.opacity(0.25)
                            : CarboneTheme.borderDark.opacity(0.5),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
