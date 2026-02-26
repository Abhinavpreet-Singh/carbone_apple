import SwiftUI

// MARK: - Market View (Hub)
struct MarketView: View {
    @EnvironmentObject var store: CarboneStore
    @State private var appear = false

    private let sections: [(String, String, String, String, Color)] = [
        ("chart.line.uptrend.xyaxis.circle.fill", "Market Overview",
         "Global carbon economy & how it works", "globe.europe.africa.fill", CarboneTheme.forestMid),
        ("leaf.arrow.circlepath",                  "How to Earn Credits",
         "5-step path from land to revenue", "money.circle.fill", CarboneTheme.leafGreen),
        ("building.2.fill",                        "Carbon Exchanges",
         "Registries, pricing & where to list", "list.bullet.clipboard.fill", CarboneTheme.goldWarm),
        ("banknote.fill",                          "Global Prices",
         "Live benchmarks by region", "chart.bar.fill", CarboneTheme.mintAccent),
    ]

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                CarboneTheme.sandLight.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Hero header
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                Image(systemName: "chart.line.uptrend.xyaxis.circle.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(CarboneTheme.mintAccent)
                                Text("CARBON MARKET")
                                    .font(.system(size: 10, weight: .heavy))
                                    .tracking(2)
                                    .foregroundColor(CarboneTheme.textOnDarkSub)
                            }
                            Text("Global\nCarbon Economy")
                                .font(.system(size: 28, weight: .bold, design: .serif))
                                .foregroundColor(CarboneTheme.textPrimary)
                                .lineSpacing(2)
                            Text("Navigate pricing, exchanges, and selling strategies worldwide.")
                                .font(CarboneFont.body(13))
                                .foregroundColor(CarboneTheme.textMuted)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 22)
                        .padding(.top, 20)
                        .padding(.bottom, 6)
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : -12)
                        .animation(.easeOut(duration: 0.5), value: appear)

                        // Main section cards
                        VStack(spacing: 16) {
                            ForEach(Array(sections.enumerated()), id: \.1.1) { idx, sec in
                                NavigationLink(destination: marketDestination(idx)) {
                                    HStack(alignment: .center, spacing: 16) {
                                        ZStack {
                                            RoundedRectangle(cornerRadius: 16)
                                                .fill(sec.4.opacity(0.12))
                                                .frame(width: 64, height: 64)
                                            Image(systemName: sec.0)
                                                .font(.system(size: 24))
                                                .foregroundColor(sec.4)
                                        }
                                        VStack(alignment: .leading, spacing: 5) {
                                            Text(sec.1)
                                                .font(CarboneFont.subheading(15))
                                                .foregroundColor(CarboneTheme.textPrimary)
                                            Text(sec.2)
                                                .font(CarboneFont.body(12))
                                                .foregroundColor(CarboneTheme.textMuted)
                                                .lineSpacing(2)
                                                .fixedSize(horizontal: false, vertical: true)
                                        }
                                        Spacer(minLength: 0)
                                        ZStack {
                                            Circle()
                                                .fill(sec.4.opacity(0.08))
                                                .frame(width: 44, height: 44)
                                            Image(systemName: sec.3)
                                                .font(.system(size: 16))
                                                .foregroundColor(sec.4.opacity(0.3))
                                        }
                                    }
                                    .padding(18)
                                    .background(
                                        RoundedRectangle(cornerRadius: 18)
                                            .fill(Color.white)
                                            .overlay(RoundedRectangle(cornerRadius: 18).stroke(sec.4.opacity(0.15), lineWidth: 1))
                                    )
                                    .shadow(color: .black.opacity(0.04), radius: 8, y: 3)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : 16)
                        .animation(.easeOut(duration: 0.6).delay(0.1), value: appear)

                        // Quick fact
                        HStack(spacing: 12) {
                            VStack(spacing: 2) {
                                Text("$2B+")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundColor(CarboneTheme.leafGreen)
                                Text("2023 VCM value")
                                    .font(CarboneFont.label(10))
                                    .foregroundColor(CarboneTheme.textMuted)
                            }
                            Divider()
                            VStack(spacing: 2) {
                                Text("140+")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundColor(CarboneTheme.leafGreen)
                                Text("countries active")
                                    .font(CarboneFont.label(10))
                                    .foregroundColor(CarboneTheme.textMuted)
                            }
                            Divider()
                            VStack(spacing: 2) {
                                Text("~7B")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundColor(CarboneTheme.leafGreen)
                                Text("tCO₂ offset")
                                    .font(CarboneFont.label(10))
                                    .foregroundColor(CarboneTheme.textMuted)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(16)
                        .background(CarboneTheme.leafGreen.opacity(0.04))
                        .cornerRadius(14)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(CarboneTheme.leafGreen.opacity(0.12), lineWidth: 1))
                        .padding(.horizontal, 20)
                        .padding(.top, 32)
                        .opacity(appear ? 1 : 0)
                        .animation(.easeOut(duration: 0.55).delay(0.2), value: appear)

                        Spacer().frame(height: 100)
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear { withAnimation(.easeOut(duration: 0.6)) { appear = true } }
        }
    }

    @ViewBuilder
    private func marketDestination(_ index: Int) -> some View {
        switch index {
        case 0: MarketOverviewView()
        case 1: HowToEarnView()
        case 2: ExchangesDetailView()
        case 3: GlobalPricesView().environmentObject(store)
        default: EmptyView()
        }
    }
}

// MARK: - 1. Market Overview
private struct MarketOverviewView: View {
    var body: some View {
        ZStack(alignment: .top) {
            CarboneTheme.sandLight.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // Title
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Market Overview")
                            .font(.system(size: 26, weight: .bold, design: .serif))
                            .foregroundColor(CarboneTheme.textPrimary)
                        Text("How the global carbon economy works")
                            .font(CarboneFont.body(13))
                            .foregroundColor(CarboneTheme.textMuted)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 12)

                    // What is a Carbon Credit
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 10) {
                            Image(systemName: "leaf.circle.fill")
                                .font(.system(size: 22))
                                .foregroundColor(CarboneTheme.leafGreen)
                            Text("What is a Carbon Credit?")
                                .font(CarboneFont.subheading(15))
                                .foregroundColor(CarboneTheme.textPrimary)
                        }
                        Text("One carbon credit represents one tonne of CO₂ removed or avoided. Created through verified land management projects and bought by companies aiming for net-zero targets.")
                            .font(CarboneFont.body(13))
                            .foregroundColor(CarboneTheme.textMuted)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(18)
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
                    .padding(.horizontal, 20)

                    // Two Global Markets
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Two Global Markets")
                            .font(CarboneFont.subheading(15))
                            .foregroundColor(CarboneTheme.textPrimary)
                            .padding(.horizontal, 22)

                        // Compliance
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 10) {
                                ZStack {
                                    Circle().fill(Color(hex: "#6366F1").opacity(0.1)).frame(width: 36, height: 36)
                                    Image(systemName: "gavel.fill").font(.system(size: 14)).foregroundColor(Color(hex: "#6366F1"))
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Compliance")
                                        .font(CarboneFont.subheading(14))
                                        .foregroundColor(CarboneTheme.textPrimary)
                                    Text("Mandatory")
                                        .font(CarboneFont.label(11))
                                        .foregroundColor(Color(hex: "#6366F1"))
                                }
                            }
                            Text("Governments mandate emission caps. Companies must buy credits or pay fines.\n\nExamples: EU ETS, India CCTS, UK ETS.")
                                .font(CarboneFont.body(13))
                                .foregroundColor(CarboneTheme.textMuted)
                                .lineSpacing(3)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(18)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
                        .padding(.horizontal, 20)

                        // Voluntary
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 10) {
                                ZStack {
                                    Circle().fill(CarboneTheme.leafGreen.opacity(0.1)).frame(width: 36, height: 36)
                                    Image(systemName: "handshake.fill").font(.system(size: 14)).foregroundColor(CarboneTheme.leafGreen)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Voluntary")
                                        .font(CarboneFont.subheading(14))
                                        .foregroundColor(CarboneTheme.textPrimary)
                                    Text("Optional")
                                        .font(CarboneFont.label(11))
                                        .foregroundColor(CarboneTheme.leafGreen)
                                }
                            }
                            Text("Companies buy credits for net-zero pledges and ESG goals. Prices vary by project quality and co-benefits.\n\nExamples: Gold Standard, Verra VCS, ACR.")
                                .font(CarboneFont.body(13))
                                .foregroundColor(CarboneTheme.textMuted)
                                .lineSpacing(3)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(18)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
                        .padding(.horizontal, 20)
                    }

                    Spacer().frame(height: 40)
                }
            }
        }
        .navigationTitle("Market Overview")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 2. How to Earn
private struct HowToEarnView: View {
    private let steps: [(String, String, String, String, Color)] = [
        ("1", "leaf.fill",            "Estimate Your Potential",  "Use Carbone to calculate how many credits your land can generate each year.",                      CarboneTheme.leafGreen),
        ("2", "person.2.fill",        "Join an Aggregator",       "Pool credits with nearby farms through platforms like EcoAct or South Pole to meet minimums.",     CarboneTheme.mintAccent),
        ("3", "checkmark.seal.fill",  "Get Verification",         "A third-party auditor validates your monitoring records and baseline data.",                       CarboneTheme.forestMid),
        ("4", "list.clipboard.fill",  "Register Project",         "List on Verra VCS, Gold Standard, or a national registry for buyer discovery.",                    Color(hex: "#6366F1")),
        ("5", "banknote.fill",        "Sell & Get Paid",          "Buyers purchase and permanently retire your credits. Payment typically within 30–90 days.",         CarboneTheme.goldWarm),
    ]

    var body: some View {
        ZStack(alignment: .top) {
            CarboneTheme.sandLight.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // Title
                    VStack(alignment: .leading, spacing: 6) {
                        Text("How to Earn Credits")
                            .font(.system(size: 26, weight: .bold, design: .serif))
                            .foregroundColor(CarboneTheme.textPrimary)
                        Text("5-step path from land to revenue")
                            .font(CarboneFont.body(13))
                            .foregroundColor(CarboneTheme.textMuted)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 12)

                    // Timeline card
                    VStack(spacing: 0) {
                        ForEach(steps, id: \.0) { num, icon, title, desc, color in
                            HStack(alignment: .top, spacing: 16) {
                                // Left: icon + connector
                                VStack(spacing: 0) {
                                    ZStack {
                                        Circle()
                                            .fill(color.opacity(0.12))
                                            .frame(width: 44, height: 44)
                                        Image(systemName: icon)
                                            .font(.system(size: 17))
                                            .foregroundColor(color)
                                    }
                                    if num != "5" {
                                        Rectangle()
                                            .fill(color.opacity(0.18))
                                            .frame(width: 2)
                                            .frame(maxHeight: .infinity)
                                            .padding(.top, 6)
                                    }
                                }
                                .frame(width: 44)

                                // Right: text
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("STEP \(num)")
                                        .font(.system(size: 10, weight: .heavy))
                                        .tracking(1)
                                        .foregroundColor(color)
                                    Text(title)
                                        .font(CarboneFont.subheading(15))
                                        .foregroundColor(CarboneTheme.textPrimary)
                                    Text(desc)
                                        .font(CarboneFont.body(13))
                                        .foregroundColor(CarboneTheme.textMuted)
                                        .lineSpacing(3)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .padding(.bottom, num == "5" ? 4 : 20)
                            }
                        }
                    }
                    .padding(20)
                    .background(Color.white)
                    .cornerRadius(18)
                    .shadow(color: .black.opacity(0.04), radius: 8, y: 3)
                    .padding(.horizontal, 20)

                    Spacer().frame(height: 40)
                }
            }
        }
        .navigationTitle("How to Earn")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 3. Exchanges Detail
private struct ExchangesDetailView: View {
    private let exchanges: [(String, String, String, String, Color, String)] = [
        ("Verra VCS",      "Global",         "Voluntary",  "World's largest voluntary program. 1,800+ projects.", CarboneTheme.leafGreen, "$3–$50"),
        ("Gold Standard",  "Global",         "Voluntary",  "Founded by WWF. Premium for SDG co-benefits.",        CarboneTheme.goldWarm,  "$10–$60"),
        ("India CCTS",     "India",          "Compliance", "BEE-administered domestic carbon market.",             Color(hex: "#FF9933"),  "₹400–₹2,600"),
        ("EU ETS",         "EU",             "Compliance", "Covers ~40% of EU greenhouse gas emissions.",          Color(hex: "#003399"),  "€50–€70"),
        ("UK ETS",         "UK",             "Compliance", "Includes aviation and shipping sectors.",              Color(hex: "#C8102E"),  "£40–£55"),
        ("ACR",            "North America",  "Voluntary",  "US-based program. Strong soil carbon focus.",          Color(hex: "#3B82F6"),  "$8–$30"),
    ]

    var body: some View {
        ZStack(alignment: .top) {
            CarboneTheme.sandLight.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // Title
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Carbon Exchanges")
                            .font(.system(size: 26, weight: .bold, design: .serif))
                            .foregroundColor(CarboneTheme.textPrimary)
                        Text("Where credits are issued and traded")
                            .font(CarboneFont.body(13))
                            .foregroundColor(CarboneTheme.textMuted)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 12)

                    // Exchange cards
                    VStack(spacing: 14) {
                        ForEach(exchanges, id: \.0) { name, region, type, desc, color, price in
                            VStack(alignment: .leading, spacing: 12) {
                                // Top row: name + price
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text(name)
                                            .font(CarboneFont.subheading(16))
                                            .foregroundColor(CarboneTheme.textPrimary)
                                        HStack(spacing: 8) {
                                            Label(region, systemImage: "mappin")
                                                .font(CarboneFont.label(11))
                                                .foregroundColor(CarboneTheme.textMuted)
                                            Text(type)
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundColor(color)
                                                .padding(.horizontal, 7)
                                                .padding(.vertical, 3)
                                                .background(color.opacity(0.1))
                                                .cornerRadius(6)
                                        }
                                    }
                                    Spacer()
                                    Text(price)
                                        .font(.system(size: 13, weight: .bold, design: .rounded))
                                        .foregroundColor(color)
                                        .padding(.top, 2)
                                }
                                // Description
                                Text(desc)
                                    .font(CarboneFont.body(13))
                                    .foregroundColor(CarboneTheme.textMuted)
                                    .lineSpacing(2)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(16)
                            .background(Color.white)
                            .cornerRadius(14)
                            .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
                        }
                    }
                    .padding(.horizontal, 20)

                    Spacer().frame(height: 40)
                }
            }
        }
        .navigationTitle("Exchanges")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 4. Global Prices
private struct GlobalPricesView: View {
    @EnvironmentObject var store: CarboneStore

    var body: some View {
        ZStack(alignment: .top) {
            CarboneTheme.sandLight.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // Title
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Global Price Snapshot")
                            .font(.system(size: 26, weight: .bold, design: .serif))
                            .foregroundColor(CarboneTheme.textPrimary)
                        Text("Voluntary market benchmarks")
                            .font(CarboneFont.body(13))
                            .foregroundColor(CarboneTheme.textMuted)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 12)

                    // Price grid
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                        ForEach(AppCountry.allCases) { country in
                            let isActive = store.userCountry == country
                            VStack(spacing: 12) {
                                // Flag + check
                                HStack {
                                    Text(flagEmoji(country))
                                        .font(.system(size: 26))
                                    Spacer()
                                    if isActive {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 14))
                                            .foregroundColor(CarboneTheme.mintAccent)
                                    }
                                }
                                // Country name
                                Text(country.rawValue)
                                    .font(CarboneFont.subheading(13))
                                    .foregroundColor(CarboneTheme.textPrimary)
                                    .lineLimit(2)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                // Price
                                Text(country.currencySymbol + String(format: "%.0f", country.defaultCarbonPrice))
                                    .font(.system(size: 22, weight: .bold, design: .rounded))
                                    .foregroundColor(isActive ? CarboneTheme.forestMid : CarboneTheme.textPrimary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Text("per tCO₂")
                                    .font(CarboneFont.label(10))
                                    .foregroundColor(CarboneTheme.textMuted)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(16)
                            .background(isActive ? CarboneTheme.leafGreen.opacity(0.06) : Color.white)
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(isActive ? CarboneTheme.leafGreen.opacity(0.3) : CarboneTheme.border, lineWidth: isActive ? 1.5 : 0.5)
                            )
                            .shadow(color: .black.opacity(0.03), radius: 5, y: 2)
                        }
                    }
                    .padding(.horizontal, 20)

                    Spacer().frame(height: 40)
                }
            }
        }
        .navigationTitle("Global Prices")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func flagEmoji(_ country: AppCountry) -> String {
        switch country {
        case .india: return "🇮🇳"
        case .usa: return "🇺🇸"
        case .eu: return "🇪🇺"
        case .uk: return "🇬🇧"
        case .other: return "🌐"
        }
    }
}

