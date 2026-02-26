import SwiftUI

// MARK: - Market View
struct MarketView: View {
    @EnvironmentObject var store: CarboneStore
    @State private var appear = false
    @State private var expandedId: UUID? = nil

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                CarboneTheme.sandLight.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Header
                        MarketHeader()
                            .opacity(appear ? 1 : 0)
                            .offset(y: appear ? 0 : -10)
                            .animation(.easeOut(duration: 0.5), value: appear)

                        // Price tiles
                        PriceTilesSection()
                            .environmentObject(store)
                            .opacity(appear ? 1 : 0)
                            .offset(y: appear ? 0 : 12)
                            .animation(.easeOut(duration: 0.55).delay(0.1), value: appear)

                        // Exchanges
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader("Carbon Exchanges", subtitle: "Major registries")
                                .padding(.horizontal, 20)
                                .padding(.top, 28)

                            ForEach(marketExchanges) { ex in
                                ExchangeCard(exchange: ex, isExpanded: expandedId == ex.id) {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                        expandedId = expandedId == ex.id ? nil : ex.id
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                        .opacity(appear ? 1 : 0)
                        .animation(.easeOut(duration: 0.6).delay(0.2), value: appear)

                        // How it works
                        HowItWorksSection()
                            .padding(.top, 28)
                            .opacity(appear ? 1 : 0)
                            .animation(.easeOut(duration: 0.6).delay(0.3), value: appear)

                        // Corporate buyers
                        CorporateBuyersSection()
                            .padding(.top, 28)
                            .opacity(appear ? 1 : 0)
                            .animation(.easeOut(duration: 0.6).delay(0.4), value: appear)

                        Spacer().frame(height: 90)
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear { withAnimation(.easeOut(duration: 0.6)) { appear = true } }
        }
    }
}

// MARK: - Header
private struct MarketHeader: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Carbon Market")
                .font(.system(size: 26, weight: .bold, design: .serif))
                .foregroundColor(CarboneTheme.textPrimary)
            Text("Live benchmarks · Offline reference")
                .font(CarboneFont.label(12))
                .foregroundColor(CarboneTheme.textMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 22)
        .padding(.top, 20)
        .padding(.bottom, 14)
    }
}

// MARK: - Price Tiles
private struct PriceTilesSection: View {
    @EnvironmentObject var store: CarboneStore

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(AppCountry.allCases) { country in
                    PriceTile(
                        country: country,
                        isActive: store.userCountry == country
                    )
                }
            }
            .padding(.horizontal, 20)
        }
    }
}

private struct PriceTile: View {
    let country: AppCountry
    let isActive: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(country.currencyCode)
                    .font(CarboneFont.label(11))
                    .foregroundColor(isActive ? CarboneTheme.mintAccent : CarboneTheme.textMuted)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background((isActive ? CarboneTheme.mintAccent : CarboneTheme.textMuted).opacity(0.1))
                    .cornerRadius(20)
                Spacer()
                if isActive {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundColor(CarboneTheme.mintAccent)
                }
            }
            Text(country.rawValue)
                .font(CarboneFont.subheading(13))
                .foregroundColor(CarboneTheme.textPrimary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            Text(country.currencySymbol + String(format: "%.0f", country.defaultCarbonPrice))
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(isActive ? CarboneTheme.forestMid : CarboneTheme.textPrimary)
            Text("per tCO₂  (voluntary)")
                .font(CarboneFont.label(10))
                .foregroundColor(CarboneTheme.textMuted)
        }
        .frame(width: 140)
        .padding(16)
        .background(isActive ? CarboneTheme.leafGreen.opacity(0.06) : Color.white)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isActive ? CarboneTheme.leafGreen.opacity(0.3) : CarboneTheme.border, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
    }
}

// MARK: - Exchange Card
private struct MarketExchange: Identifiable {
    let id = UUID()
    let name: String
    let acronym: String
    let region: String
    let type: String
    let detail: String
    let icon: String
    let accentColor: Color
}

private let marketExchanges: [MarketExchange] = [
    MarketExchange(
        name: "Verified Carbon Standard",
        acronym: "Verra VCS",
        region: "Global",
        type: "Voluntary",
        detail: "World's largest voluntary carbon market program. Projects earn VCUs (Verified Carbon Units). Widely accepted by corporates for net-zero commitments. Price range: $3–$50/tCO₂.",
        icon: "globe.americas.fill",
        accentColor: CarboneTheme.leafGreen
    ),
    MarketExchange(
        name: "Gold Standard",
        acronym: "Gold Standard",
        region: "Global",
        type: "Voluntary",
        detail: "Founded by WWF — rigorous co-benefits requirements (SDGs). Premium pricing for projects that deliver biodiversity and community welfare. Price range: $10–$60/tCO₂.",
        icon: "star.fill",
        accentColor: CarboneTheme.goldWarm
    ),
    MarketExchange(
        name: "Carbon Credit Trading Scheme",
        acronym: "India CCTS",
        region: "India",
        type: "Compliance",
        detail: "BEE-administered domestic scheme (Energy Conservation Act 2001). Agricultural and forestry projects are eligible under Article 29A amendments. Expected price: ₹400–₹2,600/tCO₂.",
        icon: "building.columns.fill",
        accentColor: Color(hex: "#FF9933")
    ),
    MarketExchange(
        name: "EU Emissions Trading System",
        acronym: "EU ETS",
        region: "European Union",
        type: "Compliance",
        detail: "World's oldest and largest cap-and-trade system. Covers ~40% of EU GHG emissions. Agricultural land use included from 2026 onward. Current price: €55–€65/tCO₂.",
        icon: "eurosign.circle.fill",
        accentColor: Color(hex: "#003399")
    ),
    MarketExchange(
        name: "UK Emissions Trading Scheme",
        acronym: "UK ETS",
        region: "United Kingdom",
        type: "Compliance",
        detail: "Post-Brexit successor to UK's EU ETS participation. Nature-based solutions eligible via voluntary offsets. Current price: £40–£50/tCO₂ allowance.",
        icon: "crown.fill",
        accentColor: Color(hex: "#C8102E")
    ),
]

private struct ExchangeCard: View {
    let exchange: MarketExchange
    let isExpanded: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Header row
            Button(action: onTap) {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(exchange.accentColor.opacity(0.1))
                            .frame(width: 40, height: 40)
                        Image(systemName: exchange.icon)
                            .font(.system(size: 16))
                            .foregroundColor(exchange.accentColor)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(exchange.acronym)
                            .font(CarboneFont.subheading(14))
                            .foregroundColor(CarboneTheme.textPrimary)
                        HStack(spacing: 6) {
                            Text(exchange.region)
                                .font(CarboneFont.label(11))
                                .foregroundColor(CarboneTheme.textMuted)
                            Text("·")
                                .foregroundColor(CarboneTheme.textMuted)
                            Text(exchange.type)
                                .font(CarboneFont.label(11))
                                .foregroundColor(exchange.accentColor)
                        }
                    }
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(CarboneTheme.textMuted)
                }
                .padding(16)
            }
            .buttonStyle(.plain)

            if isExpanded {
                Divider().padding(.horizontal, 16)
                Text(exchange.detail)
                    .font(CarboneFont.body(14))
                    .foregroundColor(CarboneTheme.textSecondary)
                    .lineSpacing(3)
                    .padding(16)
            }
        }
        .background(Color.white)
        .cornerRadius(14)
        .shadow(color: Color.black.opacity(0.05), radius: 6, y: 2)
    }
}

// MARK: - Corporate Buyers
private struct CorporateBuyersSection: View {
    private let buyers: [(String, String, String)] = [
        ("building.2.fill",   "Energy & Industry",      "Oil, cement, and steel companies buy compliance credits to meet mandatory caps under national ETS schemes."),
        ("airplane",          "Airlines & Aviation",    "CORSIA (global aviation treaty) requires airlines to offset international flight emissions with verified credits."),
        ("cpu",               "Technology Companies",   "Tech giants with net-zero pledges purchase voluntary credits to retire Scope 1, 2 & 3 emissions year on year."),
        ("building.columns", "Banks & Finance",         "Financial institutions offset portfolio emissions and fund nature-based projects as part of ESG commitments."),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader("Who Buys Carbon Credits?", subtitle: "Connecting land owners to markets")
                .padding(.horizontal, 20)

            // Buyer type cards
            VStack(spacing: 10) {
                ForEach(buyers, id: \.1) { buyer in
                    HStack(alignment: .top, spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(CarboneTheme.forestMid.opacity(0.08))
                                .frame(width: 38, height: 38)
                            Image(systemName: buyer.0)
                                .font(.system(size: 15))
                                .foregroundColor(CarboneTheme.forestMid)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text(buyer.1)
                                .font(CarboneFont.subheading(14))
                                .foregroundColor(CarboneTheme.textPrimary)
                            Text(buyer.2)
                                .font(CarboneFont.body(13))
                                .foregroundColor(CarboneTheme.textMuted)
                                .lineSpacing(2)
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }

            // How to reach buyers
            VStack(alignment: .leading, spacing: 12) {
                Text("How to Reach Buyers")
                    .font(CarboneFont.subheading(14))
                    .foregroundColor(CarboneTheme.textPrimary)
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                let steps: [(String, String, String)] = [
                    ("1", "Aggregate", "Pool credits with nearby farms via platforms like Varaha, EcoAct, or South Pole to meet minimum thresholds."),
                    ("2", "Register", "List your project on Verra VCS, Gold Standard, or India CCTS for buyer discovery and price benchmarking."),
                    ("3", "Negotiate", "Work with brokers or directly approach company CSR / sustainability teams for purchase agreements."),
                    ("4", "Deliver & Retire", "Transfer verified credits to the buyer's registry account. Credits are permanently retired — no double-counting."),
                ]

                ForEach(steps, id: \.0) { step in
                    HStack(alignment: .top, spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(CarboneTheme.mintAccent.opacity(0.15))
                                .frame(width: 28, height: 28)
                            Text(step.0)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(CarboneTheme.forestMid)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text(step.1)
                                .font(CarboneFont.subheading(14))
                                .foregroundColor(CarboneTheme.textPrimary)
                            Text(step.2)
                                .font(CarboneFont.body(13))
                                .foregroundColor(CarboneTheme.textMuted)
                                .lineSpacing(2)
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
            .padding(.vertical, 16)
            .background(CarboneTheme.mintAccent.opacity(0.05))
            .cornerRadius(16)
            .padding(.horizontal, 20)
        }
    }
}

private struct HowItWorksSection: View {
    private let steps: [(String, String, String)] = [
        ("1", "Estimate", "Use Carbone to calculate how much carbon your land can sequester per year."),
        ("2", "Document", "Record baseline land conditions, farming practices, and GPS boundaries."),
        ("3", "Verify", "Engage a third-party auditor or aggregator to validate your project formally."),
        ("4", "List & Earn", "List your credits on a registry. Buyers purchase and retire them for net-zero claims."),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader("How Credits Work", subtitle: "4 steps to earning")
                .padding(.horizontal, 20)

            ForEach(steps, id: \.0) { step in
                HStack(alignment: .top, spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(CarboneTheme.forestMid)
                            .frame(width: 28, height: 28)
                        Text(step.0)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(step.1)
                            .font(CarboneFont.subheading(14))
                            .foregroundColor(CarboneTheme.textPrimary)
                        Text(step.2)
                            .font(CarboneFont.body(13))
                            .foregroundColor(CarboneTheme.textMuted)
                            .lineSpacing(2)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
}
