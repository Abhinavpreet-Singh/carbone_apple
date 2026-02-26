import SwiftUI

// MARK: - Learn / Awareness View

struct LearnView: View {
    @State private var selectedCard: LearnCard? = nil
    @State private var appear = false
    @State private var searchText = ""
    
    private var filteredCards: [LearnCard] {
        if searchText.isEmpty { return learnCards }
        return learnCards.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.body.localizedCaseInsensitiveContains(searchText) ||
            $0.tag.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                CarboneTheme.sandLight.ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // MARK: Hero
                        LearnHero()
                            .opacity(appear ? 1 : 0)
                            .offset(y: appear ? 0 : -16)
                            .animation(.easeOut(duration: 0.6), value: appear)
                        
                        VStack(spacing: 20) {
                            // Search
                            HStack(spacing: 10) {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(CarboneTheme.textMuted)
                                TextField("Search topics...", text: $searchText)
                                    .font(CarboneFont.body(15))
                                if !searchText.isEmpty {
                                    Button { searchText = "" } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(CarboneTheme.textMuted)
                                    }
                                }
                            }
                            .padding(12)
                            .background(CarboneTheme.cardBG)
                            .cornerRadius(13)
                            .shadow(color: Color.black.opacity(0.05), radius: 5)
                            
                            // Quick tags
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(["All", "Basics", "Science", "Markets", "Farming", "Process", "Wetlands", "Access"], id: \.self) { tag in
                                        Button {
                                            searchText = tag == "All" ? "" : tag
                                        } label: {
                                            Text(tag)
                                                .font(CarboneFont.label(12))
                                                .foregroundColor(searchText == tag ? CarboneTheme.textOnDark : CarboneTheme.textSecondary)
                                                .padding(.horizontal, 14)
                                                .padding(.vertical, 7)
                                                .background(searchText == tag ? CarboneTheme.forestMid : CarboneTheme.cardBG)
                                                .cornerRadius(20)
                                        }
                                    }
                                }
                            }
                            
                            // Organic spotlight
                            if searchText.isEmpty {
                                OrganicSpotlightBanner()
                            }

                            // Cards
                            if filteredCards.isEmpty {
                                VStack(spacing: 12) {
                                    Text("🔍")
                                        .font(.system(size: 36))
                                    Text("No results for \"\(searchText)\"")
                                        .font(CarboneFont.body(15))
                                        .foregroundColor(CarboneTheme.textMuted)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 48)
                            } else {
                                LazyVStack(spacing: 14) {
                                    ForEach(filteredCards) { card in
                                        LearnCardView(card: card)
                                            .onTapGesture { selectedCard = card }
                                    }
                                }
                            }
                            
                            // Fact banner
                            CarbonFactBanner()
                            
                            Spacer().frame(height: 80)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : 12)
                        .animation(.easeOut(duration: 0.6).delay(0.2), value: appear)
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                withAnimation { appear = true }
            }
            .sheet(item: $selectedCard) { card in
                LearnCardDetailSheet(card: card)
            }
        }
    }
}

// MARK: - Learn Hero

private struct LearnHero: View {
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            CarboneTheme.heroGradient
            VStack(alignment: .leading, spacing: 6) {
                Text("📚 Learn")
                    .font(CarboneFont.label(12))
                    .tracking(3)
                    .foregroundColor(CarboneTheme.textOnDarkSub)
                Text("Carbon Credits\nDemystified")
                    .font(CarboneFont.display(30))
                    .foregroundColor(.white)
                Text("Offline knowledge for real-world action")
                    .font(CarboneFont.body(14))
                    .foregroundColor(CarboneTheme.textOnDarkSub)
                    .padding(.top, 2)
            }
            .padding(24)
        }
        .frame(height: 180)
    }
}

// MARK: - Learn Card View (collapsed)

private struct LearnCardView: View {
    let card: LearnCard
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(card.accent.opacity(0.12))
                    .frame(width: 50, height: 50)
                Text(card.icon)
                    .font(.system(size: 24))
            }
            
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    ChipTag(label: card.tag, color: card.accent)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(CarboneTheme.textMuted)
                }
                Text(card.title)
                    .font(CarboneFont.subheading(15))
                    .foregroundColor(CarboneTheme.textPrimary)
                Text(card.body)
                    .font(CarboneFont.body(13))
                    .foregroundColor(CarboneTheme.textMuted)
                    .lineLimit(2)
            }
        }
        .carboneCard(padding: 16, corner: 16)
    }
}

// MARK: - Learn Card Detail Sheet

struct LearnCardDetailSheet: View {
    let card: LearnCard
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Icon header
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(card.accent.opacity(0.10))
                            .frame(height: 160)
                        VStack(spacing: 10) {
                            Text(card.icon)
                                .font(.system(size: 52))
                            ChipTag(label: card.tag, color: card.accent)
                        }
                    }
                    
                    Text(card.title)
                        .font(CarboneFont.display(26))
                        .foregroundColor(CarboneTheme.textPrimary)
                    
                    Text(card.body)
                        .font(CarboneFont.body(16))
                        .foregroundColor(CarboneTheme.textSecondary)
                        .lineSpacing(6)
                    
                    // Key takeaway
                    HStack(alignment: .top, spacing: 12) {
                        Text("💡")
                            .font(.title3)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Key Takeaway")
                                .font(CarboneFont.subheading(14))
                                .foregroundColor(card.accent)
                            Text(keyTakeaway(for: card))
                                .font(CarboneFont.body(14))
                                .foregroundColor(CarboneTheme.textSecondary)
                        }
                    }
                    .padding(16)
                    .background(card.accent.opacity(0.08))
                    .cornerRadius(14)
                    
                    Spacer(minLength: 40)
                }
                .padding(24)
            }
            .background(CarboneTheme.warmWhite.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(CarboneTheme.forestMid)
                }
            }
        }
    }
    
    func keyTakeaway(for card: LearnCard) -> String {
        switch card.tag {
        case "Basics":   return "1 carbon credit = 1 tonne of CO₂ removed or avoided. Globally standardised."
        case "Science":  return "IPCC Tier-1 defaults are a globally accepted baseline used by every registry."
        case "Markets":  return "Carbon markets exist on every continent — voluntary and compliance."
        case "Farming":  return "No-till + cover crops can double your sequestration rate, anywhere in the world."
        case "Process":  return "Small farmers worldwide can pool via aggregators to meet minimum thresholds."
        case "Wetlands": return "Mangroves and wetlands are the most carbon-dense ecosystems on Earth."
        case "Access":   return "Offline tools eliminate connectivity as a barrier to climate participation."
        default:         return "Understanding carbon markets is the first step to participating in them."
        }
    }
}

// MARK: - Fact Banner

private struct CarbonFactBanner: View {
    private let facts = [
        "The global voluntary carbon market surpassed $2 billion in 2023 and is projected to reach $50B by 2030",
        "Mangroves sequester carbon up to 6× faster than tropical forests — and cover just 0.1% of Earth's land",
        "Over 140 countries have net-zero targets covering 90% of global GDP — all need carbon offsets to get there",
        "Small-scale land owners hold more than 40% of the world's carbon-sequestering forests and soils",
        "No-till cultivation saves 30–40% on fuel costs while boosting soil carbon year on year",
        "The EU ETS set a record price of €98/tCO₂ in 2023 — driving global voluntary prices higher",
        "Agroforestry could sequester up to 1.1 billion tonnes of CO₂ globally every year if widely adopted",
        "CORSIA requires all international airlines to offset growth in CO₂ from 2019 baseline levels"
    ]
    @State private var currentIdx = 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("📊 Did You Know?")
                    .font(CarboneFont.subheading(14))
                    .foregroundColor(.white)
                Spacer()
                Text("\(currentIdx + 1)/\(facts.count)")
                    .font(CarboneFont.label(11))
                    .foregroundColor(CarboneTheme.textOnDarkSub)
            }
            Text(facts[currentIdx])
                .font(CarboneFont.body(14))
                .foregroundColor(.white)
                .animation(.easeInOut, value: currentIdx)
            
            HStack(spacing: 5) {
                ForEach(0..<facts.count, id: \.self) { i in
                    Circle()
                        .fill(i == currentIdx ? Color.white : Color.white.opacity(0.3))
                        .frame(width: 5, height: 5)
                }
            }
        }
        .padding(18)
        .background(CarboneTheme.forestMid)
        .cornerRadius(18)
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(3.5))
                withAnimation {
                    currentIdx = (currentIdx + 1) % facts.count
                }
            }
        }
    }
}

// MARK: - Organic Spotlight Banner
private struct OrganicSpotlightBanner: View {
    private let practices: [(String, String, String)] = [
        ("Conventional",    "×1.00", "Baseline — no bonus credits"),
        ("No-Till / Conservation", "×1.25", "+25% more credits vs conventional"),
        ("Organic",         "×1.40", "+40% credits + premium buyer demand"),
        ("Agroecological",  "×1.60", "+60% credits — highest soil carbon"),
        ("Reforestation",   "×2.00", "×2 base rate — tree planting projects"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "arrow.up.right.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(CarboneTheme.leafGreen)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Farming Practice Multipliers")
                        .font(CarboneFont.subheading(14))
                        .foregroundColor(CarboneTheme.textPrimary)
                    Text("How your practice affects carbon credit earnings")
                        .font(CarboneFont.label(11))
                        .foregroundColor(CarboneTheme.textMuted)
                }
            }

            VStack(spacing: 0) {
                ForEach(practices, id: \.0) { name, mult, note in
                    let isOrganic = name == "Organic"
                    HStack(spacing: 12) {
                        Text(mult)
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(isOrganic ? .white : CarboneTheme.leafGreen)
                            .frame(width: 44)
                            .padding(.vertical, 4)
                            .background(isOrganic ? CarboneTheme.leafGreen : CarboneTheme.leafGreen.opacity(0.1))
                            .cornerRadius(8)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(name)
                                .font(CarboneFont.subheading(12))
                                .foregroundColor(CarboneTheme.textPrimary)
                            Text(note)
                                .font(CarboneFont.label(11))
                                .foregroundColor(isOrganic ? CarboneTheme.leafGreen : CarboneTheme.textMuted)
                        }
                        Spacer()
                        if isOrganic {
                            Text("RECOMMENDED")
                                .font(.system(size: 9, weight: .heavy))
                                .tracking(0.5)
                                .foregroundColor(.white)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(CarboneTheme.leafGreen)
                                .cornerRadius(6)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(isOrganic ? CarboneTheme.leafGreen.opacity(0.05) : Color.clear)
                    if name != "Reforestation" { Divider().padding(.leading, 12) }
                }
            }
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.04), radius: 4, y: 2)

            Text("Organic farming also attracts premium buyers who pay 15–30% above market rate for certified organic carbon credits.")
                .font(CarboneFont.body(12))
                .foregroundColor(CarboneTheme.textMuted)
                .lineSpacing(2)
        }
        .padding(16)
        .background(CarboneTheme.leafGreen.opacity(0.05))
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(CarboneTheme.leafGreen.opacity(0.2), lineWidth: 1))
    }
}
