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
                                    ForEach(["All", "Basics", "Science", "Markets", "Farming", "Process", "Blue Carbon", "Access"], id: \.self) { tag in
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
        case "Basics":      return "1 carbon credit = 1 tonne of CO₂ removed or avoided."
        case "Science":     return "IPCC Tier-1 defaults provide a standardized, globally accepted baseline."
        case "Markets":     return "India's CCTS is creating domestic demand for agricultural carbon credits."
        case "Farming":     return "No-till + cover crops can double your carbon sequestration rate."
        case "Process":     return "Small farmers can pool via aggregators to meet minimum registry thresholds."
        case "Blue Carbon":  return "Mangroves are the most carbon-dense ecosystems on Earth."
        case "Access":      return "Offline tools eliminate connectivity as a barrier to climate participation."
        default:            return "Understanding carbon markets is the first step to participating in them."
        }
    }
}

// MARK: - Fact Banner

private struct CarbonFactBanner: View {
    private let facts = [
        "🌱 India has 4.6 million hectares suitable for carbon farming",
        "💰 Carbon prices are expected to reach ₹4,000/tCO₂ by 2030",
        "🌊 Mangroves sequester carbon 5× faster than tropical forests",
        "🚀 India's voluntary carbon market grew 40% in 2024",
        "🌾 No-till farming also saves 30–40% on fuel costs"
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
