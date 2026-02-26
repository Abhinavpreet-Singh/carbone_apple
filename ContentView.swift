import SwiftUI

// MARK: - App Phase
private enum AppPhase {
    case splash
    case onboarding
    case tutorial
    case app
}

// MARK: - Root Content View
struct ContentView: View {
    @StateObject private var store = CarboneStore()
    @AppStorage("carbone_username") private var savedUsername = ""
    @AppStorage("carbone_role")     private var savedRole     = ""
    @AppStorage("carbone_country")  private var savedCountry  = AppCountry.india.rawValue

    @State private var phase: AppPhase = .splash
    @State private var activeTab: AppTab = .dashboard

    var body: some View {
        ZStack {
            switch phase {
            case .splash:
                SplashView {
                    withAnimation(.easeIn(duration: 0.25)) {
                        // If user already onboarded → skip onboarding
                        phase = savedUsername.isEmpty ? .onboarding : .app
                    }
                }
                .transition(.opacity)
                .zIndex(2)

            case .onboarding:
                OnboardingView { name, role, country in
                    savedUsername         = name
                    savedRole             = role.rawValue
                    savedCountry          = country.rawValue
                    store.displayName     = name
                    store.userRole        = role.rawValue
                    store.userCountry     = country
                    withAnimation(.easeInOut(duration: 0.45)) { phase = .tutorial }
                }
                .transition(.opacity)
                .zIndex(1)

            case .tutorial:
                TutorialView {
                    withAnimation(.easeInOut(duration: 0.45)) { phase = .app }
                }
                .transition(.opacity)
                .zIndex(1)

            case .app:
                MainTabView(activeTab: $activeTab)
                    .environmentObject(store)
                    .transition(.opacity)
                    .zIndex(0)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: phase)
        .onAppear {
            // Hydrate store with persisted user info
            store.displayName = savedUsername
            store.userRole    = savedRole
            store.userCountry = AppCountry(rawValue: savedCountry) ?? .india
        }
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @Binding var activeTab: AppTab
    @EnvironmentObject var store: CarboneStore
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Tab content
            Group {
                switch activeTab {
                case .dashboard:
                    DashboardView(activeTab: $activeTab)
                        .environmentObject(store)
                        .transition(.opacity)
                case .calculator:
                    CalculatorView()
                        .environmentObject(store)
                        .transition(.opacity)
                case .learn:
                    LearnView()
                        .transition(.opacity)
                case .market:
                    MarketView()
                        .environmentObject(store)
                        .transition(.opacity)
                case .settings:
                    SettingsView()
                        .environmentObject(store)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: activeTab)
            
            // Custom bottom tab bar
            CarboneTabBar(activeTab: $activeTab)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Custom Tab Bar
struct CarboneTabBar: View {
    @Binding var activeTab: AppTab
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.rawValue) { tab in
                CarboneTabItem(tab: tab, isSelected: activeTab == tab) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        activeTab = tab
                    }
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 10)
        .padding(.bottom, 28)
        .background(
            ZStack {
                CarboneTheme.forestDark
                    .cornerRadius(28, corners: [.topLeft, .topRight])
                
                // Subtle top border glow
                VStack {
                    Rectangle()
                        .fill(CarboneTheme.leafGreen.opacity(0.25))
                        .frame(height: 1)
                    Spacer()
                }
                .cornerRadius(28, corners: [.topLeft, .topRight])
            }
        )
        .shadow(color: Color.black.opacity(0.25), radius: 20, y: -4)
    }
}

// MARK: - Tab Item
private struct CarboneTabItem: View {
    let tab: AppTab
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                ZStack {
                    if isSelected {
                        Capsule()
                            .fill(CarboneTheme.leafGreen.opacity(0.2))
                            .frame(width: 52, height: 30)
                    }
                    Image(systemName: tab.icon)
                        .font(.system(size: isSelected ? 18 : 16, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(isSelected ? CarboneTheme.mintAccent : CarboneTheme.textOnDarkSub.opacity(0.6))
                }
                Text(tab.rawValue)
                    .font(CarboneFont.label(10))
                    .foregroundColor(isSelected ? CarboneTheme.mintAccent : CarboneTheme.textOnDarkSub.opacity(0.6))
                    .animation(.easeOut(duration: 0.2), value: isSelected)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Corner Radius Helper
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat
    var corners: UIRectCorner
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
