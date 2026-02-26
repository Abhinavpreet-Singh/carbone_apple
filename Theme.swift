import SwiftUI

// MARK: - Carbone Design System
// Color palette inspired by Vantara.in — earthy, forest, grounded

struct CarboneTheme {
    
    // MARK: Primary Palette
    static let forestDark   = Color(hex: "#1A2E1A")
    static let forestMid    = Color(hex: "#243B2A")
    static let forestLight  = Color(hex: "#3A5C40")
    static let leafGreen    = Color(hex: "#4E7C57")
    static let mintAccent   = Color(hex: "#6FAE7A")
    
    // MARK: Neutral / Cream
    static let cream        = Color(hex: "#F6F0E4")
    static let creamDark    = Color(hex: "#EDE5D0")
    static let warmWhite    = Color(hex: "#FAFAF7")
    static let sandLight    = Color(hex: "#F0EBE1")
    
    // MARK: Gold Accent — Vantara warmth
    static let goldWarm     = Color(hex: "#C4A44A")
    static let goldLight    = Color(hex: "#DFC36A")
    static let amber        = Color(hex: "#B8832A")
    
    // MARK: Text
    static let textPrimary   = Color(hex: "#1A2E1A")
    static let textSecondary = Color(hex: "#4A5C4A")
    static let textMuted     = Color(hex: "#7A8A7A")
    static let textOnDark    = Color(hex: "#F6F0E4")
    static let textOnDarkSub = Color(hex: "#C8D8C0")
    
    // MARK: Semantic
    static let success  = Color(hex: "#3D7A4A")
    static let warning  = Color(hex: "#C4A44A")
    static let danger   = Color(hex: "#8B3A3A")
    static let info     = Color(hex: "#2E5C7A")
    
    // MARK: Card & Surface
    static let cardBG      = Color.white
    static let cardBGAlt   = Color(hex: "#F8F5EE")
    static let surfaceDark = Color(hex: "#1E341E")
    static let border      = Color(hex: "#E0D8C8")
    static let borderDark  = Color(hex: "#2E4A2E")
    
    // MARK: Gradients
    static let heroGradient = LinearGradient(
        colors: [forestDark, forestMid, Color(hex: "#1F3A22")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let cardGradient = LinearGradient(
        colors: [warmWhite, cream],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let greenAccentGradient = LinearGradient(
        colors: [leafGreen, mintAccent],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    static let goldGradient = LinearGradient(
        colors: [amber, goldWarm, goldLight],
        startPoint: .leading,
        endPoint: .trailing
    )
}

// MARK: - Typography
struct CarboneFont {
    static func display(_ size: CGFloat = 38) -> Font {
        .system(size: size, weight: .bold, design: .serif)
    }
    static func heading(_ size: CGFloat = 22) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }
    static func subheading(_ size: CGFloat = 17) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }
    static func body(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }
    static func label(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }
    static func mono(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .medium, design: .monospaced)
    }
    static func metric(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
}

// MARK: - Color Hex Init
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Reusable Card Style
struct CarboneCard: ViewModifier {
    var padding: CGFloat = 20
    var cornerRadius: CGFloat = 18
    var shadowRadius: CGFloat = 8
    
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(CarboneTheme.cardBG)
            .cornerRadius(cornerRadius)
            .shadow(color: Color.black.opacity(0.07), radius: shadowRadius, x: 0, y: 3)
    }
}

struct Carbone_DarkCard: ViewModifier {
    var padding: CGFloat = 20
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(CarboneTheme.surfaceDark)
            .cornerRadius(18)
            .shadow(color: Color.black.opacity(0.25), radius: 10, x: 0, y: 4)
    }
}

extension View {
    func carboneCard(padding: CGFloat = 20, corner: CGFloat = 18) -> some View {
        self.modifier(CarboneCard(padding: padding, cornerRadius: corner))
    }
    func carboneDarkCard(padding: CGFloat = 20) -> some View {
        self.modifier(Carbone_DarkCard(padding: padding))
    }
}

// MARK: - Stat Badge
struct StatBadge: View {
    let label: String
    let value: String
    let icon: String
    var accent: Color = CarboneTheme.mintAccent
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(accent)
                Text(label)
                    .font(CarboneFont.label(11))
                    .foregroundColor(CarboneTheme.textMuted)
            }
            Text(value)
                .font(CarboneFont.metric(22))
                .foregroundColor(CarboneTheme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .carboneCard(padding: 16, corner: 14)
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title: String
    let subtitle: String?
    
    init(_ title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(CarboneFont.heading(20))
                .foregroundColor(CarboneTheme.textPrimary)
            if let sub = subtitle {
                Text(sub)
                    .font(CarboneFont.body(14))
                    .foregroundColor(CarboneTheme.textMuted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Primary Button
struct CarbonePrimaryButton: View {
    let title: String
    let icon: String
    let action: () -> Void
    var width: CGFloat? = nil
    
    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(CarboneFont.subheading(16))
                .foregroundColor(CarboneTheme.textOnDark)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .frame(maxWidth: width ?? .none)
                .background(CarboneTheme.forestMid)
                .cornerRadius(14)
                .shadow(color: CarboneTheme.forestDark.opacity(0.3), radius: 6, y: 3)
        }
    }
}

// MARK: - Chip Tag
struct ChipTag: View {
    let label: String
    var color: Color = CarboneTheme.leafGreen
    
    var body: some View {
        Text(label)
            .font(CarboneFont.label(11))
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.12))
            .cornerRadius(20)
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(color.opacity(0.3), lineWidth: 1))
    }
}
