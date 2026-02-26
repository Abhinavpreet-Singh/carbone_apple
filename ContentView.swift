import SwiftUI

// MARK: - Root Content View
struct ContentView: View {
    @StateObject private var store = CarboneStore()
    @AppStorage("carbone_onboarded") private var isOnboarded = false
    @State private var activeTab: AppTab = .dashboard
    
    var body: some View {
        if !isOnboarded {
            LandingView(isOnboarded: $isOnboarded)
                .transition(.opacity)
        } else {
            MainTabView(activeTab: $activeTab)
                .environmentObject(store)
                .transition(.opacity)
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
