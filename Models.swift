import Foundation
import SwiftUI

// MARK: - Enums

enum LandCategory: String, CaseIterable, Identifiable, Codable {
    case cropland = "Cropland / Agriculture"
    case agroforestry = "Agroforestry"
    case grassland = "Grassland / Pasture"
    case wetland = "Wetland / Mangrove"
    case degraded = "Degraded Land"
    case forest = "Community Forest"
    
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .cropland:     return "🌾"
        case .agroforestry: return "🌳"
        case .grassland:    return "🌿"
        case .wetland:      return "🌊"
        case .degraded:     return "🏜️"
        case .forest:       return "🏕️"
        }
    }
    /// Base tCO₂/ha/yr sequestration rate (IPCC Tier-1 defaults)
    var baseRate: Double {
        switch self {
        case .cropland:     return 0.30
        case .agroforestry: return 2.60
        case .grassland:    return 0.50
        case .wetland:      return 6.20
        case .degraded:     return 1.80
        case .forest:       return 3.50
        }
    }
}

enum FarmingPractice: String, CaseIterable, Identifiable, Codable {
    case conventional    = "Conventional"
    case noTill          = "No-Till / Conservation"
    case organic         = "Organic"
    case agroecological  = "Agroecological"
    case reforestation   = "Reforestation"
    
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .conventional:   return "🔧"
        case .noTill:         return "🌱"
        case .organic:        return "♻️"
        case .agroecological: return "🌍"
        case .reforestation:  return "🌲"
        }
    }
    /// Multiplier on top of base rate
    var multiplier: Double {
        switch self {
        case .conventional:   return 1.0
        case .noTill:         return 1.25
        case .organic:        return 1.40
        case .agroecological: return 1.60
        case .reforestation:  return 2.00
        }
    }
}

enum AreaUnit: String, CaseIterable, Identifiable, Codable {
    case hectares     = "ha"
    case acres        = "acres"
    case squareKm     = "km²"
    case squareMeters = "m²"
    case sqFeet       = "sq ft"
    case bigha        = "bigha"
    case guntha       = "guntha"
    case kanal        = "kanal"

    var id: String { rawValue }

    func toHectares(_ value: Double) -> Double {
        switch self {
        case .hectares:     return value
        case .acres:        return value * 0.404686
        case .squareKm:     return value * 100.0
        case .squareMeters: return value * 0.0001
        case .sqFeet:       return value * 0.0000929030
        case .bigha:        return value * 0.2023        // Pucca bigha (UP/Bihar)
        case .guntha:       return value * 0.010117      // 1 guntha = 101.17 m²
        case .kanal:        return value * 0.050586      // 1 kanal = 505.86 m² (Punjab)
        }
    }
}

enum CreditTier: String, CaseIterable, Identifiable, Codable {
    case gold          = "Gold Standard"
    case verified      = "Verified Carbon"
    case voluntary     = "Voluntary Market"
    case community     = "Community Registry"
    case custom        = "Custom Price"

    var id: String { rawValue }

    // Local-currency price per tonne CO₂
    func pricePerTon(for country: AppCountry) -> Double {
        switch (self, country) {
        case (.gold,      .india): return 2_600
        case (.verified,  .india): return 1_300
        case (.voluntary, .india): return   650
        case (.community, .india): return   400

        case (.gold,      .usa):   return 30
        case (.verified,  .usa):   return 15
        case (.voluntary, .usa):   return  8
        case (.community, .usa):   return  5

        case (.gold,      .eu):    return 65
        case (.verified,  .eu):    return 30
        case (.voluntary, .eu):    return 15
        case (.community, .eu):    return  8

        case (.gold,      .uk):    return 55
        case (.verified,  .uk):    return 25
        case (.voluntary, .uk):    return 12
        case (.community, .uk):    return  6

        default: // other / custom
            return 15
        }
    }

    // Legacy — kept for old code that doesn't pass country
    var pricePerTon: Double { pricePerTon(for: .india) }
}

enum ProjectStatus: String, Codable {
    case draft     = "Draft"
    case active    = "Active"
    case verified  = "Verified"
    case pending   = "Pending Verification"
    
    var color: Color {
        switch self {
        case .draft:    return CarboneTheme.textMuted
        case .active:   return CarboneTheme.leafGreen
        case .verified: return CarboneTheme.success
        case .pending:  return CarboneTheme.goldWarm
        }
    }
    var icon: String {
        switch self {
        case .draft:    return "pencil.circle"
        case .active:   return "arrow.triangle.2.circlepath"
        case .verified: return "checkmark.seal.fill"
        case .pending:  return "clock.badge.questionmark"
        }
    }
}

// MARK: - Carbon Calculation Engine

struct CarbonResult {
    let areaHa: Double
    let baseRate: Double          // tCO₂/ha/yr
    let rateWithPractice: Double  // tCO₂/ha/yr
    let grossAnnual: Double       // tCO₂/yr
    let verifiedAnnual: Double    // after 15% buffer
    let totalCredits: Double      // over time horizon
    let pricePerTon: Double       // INR
    let estimatedRevenue: Double  // INR
    let timeHorizon: Int
    
    static let verificationBuffer = 0.85
    
    // Insight text
    var revenueLabel: String {
        if estimatedRevenue > 100_000 {
            return String(format: "₹%.1fL", estimatedRevenue / 100_000)
        } else if estimatedRevenue > 1000 {
            return String(format: "₹%.0fK", estimatedRevenue / 1000)
        }
        return String(format: "₹%.0f", estimatedRevenue)
    }
    
    var creditLabel: String {
        String(format: "%.1f tCO₂", totalCredits)
    }
}

struct CarboneCalculator {
    static func calculate(
        areaValue: Double,
        unit: AreaUnit,
        landCategory: LandCategory,
        practice: FarmingPractice,
        creditTier: CreditTier,
        customPrice: Double,
        timeHorizon: Int,
        country: AppCountry = .india
    ) -> CarbonResult {
        let areaHa        = unit.toHectares(areaValue)
        let baseRate      = landCategory.baseRate
        let rateWPractice = baseRate * practice.multiplier
        let grossAnnual   = areaHa * rateWPractice
        let verifiedAnn   = grossAnnual * CarbonResult.verificationBuffer
        let totalCredits  = verifiedAnn * Double(timeHorizon)
        let price         = creditTier == .custom ? customPrice : creditTier.pricePerTon(for: country)
        let revenue       = totalCredits * price
        
        return CarbonResult(
            areaHa: areaHa,
            baseRate: baseRate,
            rateWithPractice: rateWPractice,
            grossAnnual: grossAnnual,
            verifiedAnnual: verifiedAnn,
            totalCredits: totalCredits,
            pricePerTon: price,
            estimatedRevenue: revenue,
            timeHorizon: timeHorizon
        )
    }
}

// MARK: - Data Model

struct CarbonProject: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var location: String
    var areaValue: Double
    var unit: AreaUnit
    var landCategory: LandCategory
    var practice: FarmingPractice
    var creditTier: CreditTier
    var customPrice: Double
    var timeHorizon: Int
    var status: ProjectStatus
    var createdAt: Date
    var progressPercent: Double
    
    var result: CarbonResult {
        CarboneCalculator.calculate(
            areaValue: areaValue,
            unit: unit,
            landCategory: landCategory,
            practice: practice,
            creditTier: creditTier,
            customPrice: customPrice,
            timeHorizon: timeHorizon
        )
    }

    func result(country: AppCountry) -> CarbonResult {
        CarboneCalculator.calculate(
            areaValue: areaValue,
            unit: unit,
            landCategory: landCategory,
            practice: practice,
            creditTier: creditTier,
            customPrice: customPrice,
            timeHorizon: timeHorizon,
            country: country
        )
    }
    
    var areaHectares: Double { unit.toHectares(areaValue) }
}

// MARK: - App Store (ObservableObject)

@MainActor
final class CarboneStore: ObservableObject {
    @Published var projects: [CarbonProject] = []
    @Published var activeTab: AppTab = .dashboard
    @Published var displayName:  String = ""
    @Published var userRole:     String = ""
    @Published var userCountry:  AppCountry = .india

    private let saveKey = "carbone_projects_v2"

    init() {
        load()
    }
    
    // MARK: CRUD
    func addProject(_ p: CarbonProject) {
        projects.insert(p, at: 0)
        save()
    }
    
    func deleteProject(at offsets: IndexSet) {
        projects.remove(atOffsets: offsets)
        save()
    }
    
    func updateProject(_ updated: CarbonProject) {
        if let idx = projects.firstIndex(where: { $0.id == updated.id }) {
            projects[idx] = updated
            save()
        }
    }
    
    // MARK: Aggregates
    var totalCredits: Double { projects.reduce(0) { $0 + $1.result.verifiedAnnual } }
    var totalRevenue: Double { projects.reduce(0) { $0 + $1.result(country: userCountry).estimatedRevenue } }
    var verifiedCount: Int  { projects.filter { $0.status == .verified }.count }

    // MARK: Currency Formatting
    var currencySymbol: String { userCountry.currencySymbol }

    func formatRevenue(_ amount: Double) -> String {
        let s = userCountry.currencySymbol
        if userCountry.usesLakhFormat {
            if amount >= 10_000_000 { return String(format: "\(s)%.2fCr", amount / 10_000_000) }
            if amount >= 100_000    { return String(format: "\(s)%.1fL",  amount / 100_000) }
            if amount >= 1_000     { return String(format: "\(s)%.0fK",  amount / 1_000) }
        } else {
            if amount >= 1_000_000 { return String(format: "\(s)%.2fM",  amount / 1_000_000) }
            if amount >= 1_000     { return String(format: "\(s)%.1fK",  amount / 1_000) }
        }
        return String(format: "\(s)%.0f", amount)
    }
    
    // MARK: Persistence
    private func save() {
        if let data = try? JSONEncoder().encode(projects) {
            UserDefaults.standard.set(data, forKey: saveKey)
        }
    }
    
    private func load() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([CarbonProject].self, from: data) {
            projects = decoded
        }
    }
}

// MARK: - Country / Currency
enum AppCountry: String, CaseIterable, Identifiable, Codable {
    case india         = "India"
    case usa           = "United States"
    case eu            = "European Union"
    case uk            = "United Kingdom"
    case other         = "Other / Global"

    var id: String { rawValue }

    var currencySymbol: String {
        switch self {
        case .india: return "₹"
        case .usa:   return "$"
        case .eu:    return "€"
        case .uk:    return "£"
        case .other: return "$"
        }
    }

    var currencyCode: String {
        switch self {
        case .india: return "INR"
        case .usa:   return "USD"
        case .eu:    return "EUR"
        case .uk:    return "GBP"
        case .other: return "USD"
        }
    }

    // Typical voluntary carbon market price (local currency / tCO₂)
    var defaultCarbonPrice: Double {
        switch self {
        case .india: return 1_200   // ₹ ~$14 VCS
        case .usa:   return 15
        case .eu:    return 58
        case .uk:    return 45
        case .other: return 15
        }
    }

    var sfSymbol: String { "globe" }

    // Is lakh/crore formatting sensible for this country?
    var usesLakhFormat: Bool { self == .india }
}

// MARK: - Navigation
enum AppTab: String, CaseIterable {
    case dashboard  = "Dashboard"
    case calculator = "Calculator"
    case learn      = "Learn"
    case market     = "Market"

    var icon: String {
        switch self {
        case .dashboard:  return "house.fill"
        case .calculator: return "leaf.fill"
        case .learn:      return "book.fill"
        case .market:     return "chart.line.uptrend.xyaxis"
        }
    }
}

// MARK: - Learn Content
struct LearnCard: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let body: String
    let tag: String
    let accent: Color
}

let learnCards: [LearnCard] = [
    LearnCard(
        icon: "🌱",
        title: "What Are Carbon Credits?",
        body: "A carbon credit represents one tonne of CO₂ removed or avoided from the atmosphere. Farmers and communities earn credits by adopting practices that capture carbon into soil and trees — and can sell them on verified markets.",
        tag: "Basics",
        accent: CarboneTheme.leafGreen
    ),
    LearnCard(
        icon: "📐",
        title: "How Sequestration Is Measured",
        body: "Scientists use IPCC Tier-1 defaults to estimate how much CO₂ a hectare of land can capture per year. Factors include land type, farming practice, and climate zone. No-till farming can boost rates by 25–40% compared to conventional tillage.",
        tag: "Science",
        accent: CarboneTheme.forestLight
    ),
    LearnCard(
        icon: "💰",
        title: "Global Carbon Markets",
        body: "Markets worldwide set different prices for carbon credits. The EU ETS trades at €50–70/tonne, the UK ETS at £40–60/tonne, and US voluntary markets at $8–30/tonne. India's CCTS enables domestic trading at ₹400–₹2,600+/tonne. Voluntary registries like Gold Standard and Verra VCS are accepted globally.",
        tag: "Markets",
        accent: CarboneTheme.goldWarm
    ),
    LearnCard(
        icon: "🌾",
        title: "Best Practices for Land Owners",
        body: "No-till cultivation, cover cropping, composting, agroforestry, and rotational grazing are proven carbon-positive practices worldwide. Combining two or more can multiply sequestration rates 1.5× to 2.5× over conventional methods — whether you farm in Asia, Africa, or the Americas.",
        tag: "Farming",
        accent: CarboneTheme.mintAccent
    ),
    LearnCard(
        icon: "📋",
        title: "How to Get Verified",
        body: "Projects need baseline documentation, monitoring plans, and third-party audits from accredited verifiers (Verra, Gold Standard, ACR). Small farmers worldwide can use aggregator platforms — like South Pole, EcoAct, or Terrasos — that pool multiple small landholders to meet minimum thresholds (~50 tCO₂/yr for most registries).",
        tag: "Process",
        accent: CarboneTheme.forestMid
    ),
    LearnCard(
        icon: "🌊",
        title: "Wetlands & Mangroves",
        body: "Mangroves sequester up to 6× more carbon per hectare than terrestrial forests. The Sundarbans alone store hundreds of millions of tonnes. Protecting coastal wetlands earns premium carbon credits at higher valuations than cropland.",
        tag: "Wetlands",
        accent: CarboneTheme.info
    ),
    LearnCard(
        icon: "📱",
        title: "Why Offline Tools Matter",
        body: "70% of Indian agricultural areas have intermittent or no broadband connectivity. Offline-first tools let farmers, NGOs, and community leaders calculate carbon potential in the field — without waiting for a signal.",
        tag: "Access",
        accent: CarboneTheme.amber
    ),
    LearnCard(
        icon: "🔄",
        title: "The Credit Lifecycle",
        body: "Credit → Earn → Verify → List → Sell → Retire. Once a buyer purchases and retires a credit, it's permanently cancelled in a public registry. This prevents double-counting and ensures real climate impact.",
        tag: "Process",
        accent: CarboneTheme.success
    )
]
