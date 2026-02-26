import SwiftUI

enum CalcStep: Int, CaseIterable {
    case projectInfo = 0
    case landDetails = 1
    case finance     = 2
    case results     = 3
    
    var title: String {
        switch self {
        case .projectInfo: return "Project Info"
        case .landDetails: return "Land Details"
        case .finance:     return "Finance"
        case .results:     return "Results"
        }
    }
    var icon: String {
        switch self {
        case .projectInfo: return "doc.text.fill"
        case .landDetails: return "map.fill"
        case .finance:     return "indianrupeesign.circle.fill"
        case .results:     return "chart.bar.fill"
        }
    }
}


struct CalculatorView: View {
    @EnvironmentObject var store: CarboneStore
    @Binding var activeTab: AppTab

    // Form state
    @State private var currentStep: CalcStep = .projectInfo
    @State private var projectName   = ""
    @State private var locationText  = ""
    @State private var areaText      = ""
    @State private var areaUnit      = AreaUnit.hectares
    @State private var landCategory  = LandCategory.cropland
    @State private var practice      = FarmingPractice.conventional
    @State private var creditTier    = CreditTier.verified
    @State private var customPriceText = ""
    @State private var timeHorizon   = 10
    @State private var showMapPicker = false
    @State private var showSavedBanner = false
    @State private var appear = false
    
    private var areaValue: Double { Double(areaText) ?? 0 }
    private var customPrice: Double { Double(customPriceText) ?? 0 }
    private var currentResult: CarbonResult {
        CarboneCalculator.calculate(
            areaValue: areaValue,
            unit: areaUnit,
            landCategory: landCategory,
            practice: practice,
            creditTier: creditTier,
            customPrice: customPrice,
            timeHorizon: timeHorizon,
            country: store.userCountry
        )
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                CarboneTheme.sandLight.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // MARK: Header + Step Bar
                    CalcHeaderBar(currentStep: $currentStep)
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 24) {
                            // Live preview card
                            if areaValue > 0 {
                                LivePreviewCard(result: currentResult)
                                    .padding(.horizontal, 20)
                                    .transition(.move(edge: .top).combined(with: .opacity))
                            }
                            
                            // Step content
                            Group {
                                switch currentStep {
                                case .projectInfo:
                                    ProjectInfoStep(
                                        name: $projectName,
                                        location: $locationText
                                    )
                                case .landDetails:
                                    LandDetailsStep(
                                        areaText: $areaText,
                                        unit: $areaUnit,
                                        landCategory: $landCategory,
                                        practice: $practice,
                                        showMapPicker: $showMapPicker
                                    )
                                case .finance:
                                    FinanceStep(
                                        creditTier: $creditTier,
                                        customPriceText: $customPriceText,
                                        timeHorizon: $timeHorizon
                                    )
                                case .results:
                                    ResultsView(
                                        result: currentResult,
                                        projectName: projectName,
                                        practice: practice,
                                        onSave: saveProject,
                                        onReset: reset
                                    )
                                }
                            }
                            .padding(.horizontal, 20)
                            .animation(.easeInOut(duration: 0.3), value: currentStep)
                            
                            // Navigation buttons
                            if currentStep != .results {
                                CalcNavButtons(
                                    currentStep: $currentStep,
                                    canAdvance: canAdvance
                                )
                                .padding(.horizontal, 20)
                            }
                            
                            Spacer().frame(height: 90)
                        }
                        .padding(.top, 20)
                    }
                }
                
                // Saved banner
                if showSavedBanner {
                    SavedBanner()
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showMapPicker) {
                MapPickerView(areaText: $areaText, locationText: $locationText)
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.6)) { appear = true }
            }
        }
    }
    
    private var canAdvance: Bool {
        switch currentStep {
        case .projectInfo:
            let hasName = projectName.trimmingCharacters(in: .whitespaces).count >= 2
            let hasLocation = locationText.trimmingCharacters(in: .whitespaces).count >= 2
            return hasName && hasLocation
        case .landDetails: return areaValue > 0
        case .finance:     return true
        case .results:     return false
        }
    }
    
    private func saveProject() {
        let p = CarbonProject(
            name: projectName.isEmpty ? "My Carbon Project" : projectName,
            location: locationText.isEmpty ? "My Land" : locationText,
            areaValue: areaValue,
            unit: areaUnit,
            landCategory: landCategory,
            practice: practice,
            creditTier: creditTier,
            customPrice: customPrice,
            timeHorizon: timeHorizon,
            status: .active,
            createdAt: Date(),
            progressPercent: 0.3
        )
        store.addProject(p)
        withAnimation(.spring()) { showSavedBanner = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation(.easeInOut(duration: 0.4)) {
                showSavedBanner = false
                activeTab = .dashboard
            }
            // Reset so user can start a new project
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation { reset() }
            }
        }
    }
    
    private func reset() {
        withAnimation {
            projectName = ""
            locationText = ""
            areaText = ""
            areaUnit = .hectares
            landCategory = .cropland
            practice = .conventional
            creditTier = .verified
            customPriceText = ""
            timeHorizon = 10
            currentStep = .projectInfo
        }
    }
}

// MARK: - Header Bar with Step Indicator

private struct CalcHeaderBar: View {
    @Binding var currentStep: CalcStep
    
    var body: some View {
        VStack(spacing: 0) {
            // Title bar
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Carbon Credit Estimator")
                        .font(CarboneFont.heading(20))
                        .foregroundColor(CarboneTheme.textOnDark)
                    Text("Carbon & Revenue Calculator")
                        .font(CarboneFont.label(12))
                        .foregroundColor(CarboneTheme.textOnDarkSub)
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 14)
            
            // Step pills
            HStack(spacing: 0) {
                ForEach(CalcStep.allCases, id: \.rawValue) { step in
                    StepPill(step: step, currentStep: currentStep)
                        .onTapGesture {
                            if step.rawValue < currentStep.rawValue {
                                withAnimation(.spring()) { currentStep = step }
                            }
                        }
                    if step != .results {
                        Rectangle()
                            .fill(step.rawValue < currentStep.rawValue ? CarboneTheme.mintAccent : CarboneTheme.leafGreen.opacity(0.3))
                            .frame(height: 1.5)
                            .frame(maxWidth: .infinity)
                            .padding(.bottom, 12)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 14)
        }
        .background(CarboneTheme.forestMid)
    }
}

private struct StepPill: View {
    let step: CalcStep
    let currentStep: CalcStep
    
    private var isActive: Bool  { step == currentStep }
    private var isDone: Bool    { step.rawValue < currentStep.rawValue }
    
    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(isActive ? CarboneTheme.cream : (isDone ? CarboneTheme.mintAccent : CarboneTheme.leafGreen.opacity(0.25)))
                    .frame(width: 32, height: 32)
                if isDone {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(CarboneTheme.forestDark)
                } else {
                    Image(systemName: step.icon)
                        .font(.system(size: 13))
                        .foregroundColor(isActive ? CarboneTheme.forestMid : CarboneTheme.textOnDarkSub)
                }
            }
            Text(step.title)
                .font(CarboneFont.label(10))
                .foregroundColor(isActive ? CarboneTheme.textOnDark : CarboneTheme.textOnDarkSub.opacity(0.7))
        }
    }
}

// MARK: - Live Preview Card

private struct LivePreviewCard: View {
    let result: CarbonResult
    @EnvironmentObject var store: CarboneStore
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("Live Estimate")
                    .font(CarboneFont.label(11))
                    .foregroundColor(CarboneTheme.textMuted)
                Text(String(format: "%.1f tCO₂/yr", result.verifiedAnnual))
                    .font(CarboneFont.metric(20))
                    .foregroundColor(CarboneTheme.textPrimary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text("Est. Revenue")
                    .font(CarboneFont.label(11))
                    .foregroundColor(CarboneTheme.textMuted)
                Text(store.formatRevenue(result.estimatedRevenue))
                    .font(CarboneFont.metric(20))
                    .foregroundColor(CarboneTheme.goldWarm)
            }
        }
        .padding(16)
        .background(CarboneTheme.cardBG)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(CarboneTheme.mintAccent.opacity(0.4), lineWidth: 1)
        )
    }
}

// MARK: - Step 1: Project Info

struct ProjectInfoStep: View {
    @Binding var name: String
    @Binding var location: String

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Project Info", subtitle: "Name your project and location")

            VStack(alignment: .leading, spacing: 6) {
                FieldLabel("Project Name")
                TextField("e.g. Village North Farm 2025", text: $name)
                    .fieldStyle()
            }

            VStack(alignment: .leading, spacing: 6) {
                FieldLabel("Location")
                TextField("e.g. Punjab, India", text: $location)
                    .fieldStyle()
                Text("On the next step you can draw your boundaries on a map or enter area manually.")
                    .font(CarboneFont.label(11))
                    .foregroundColor(CarboneTheme.textMuted)
                    .lineSpacing(2)
            }
        }
        .carboneCard()
    }
}

// MARK: - Step 2: Land Details

struct LandDetailsStep: View {
    @Binding var areaText: String
    @Binding var unit: AreaUnit
    @Binding var landCategory: LandCategory
    @Binding var practice: FarmingPractice
    @Binding var showMapPicker: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Land Details", subtitle: "Your land type and farming practice")
            
            // Area input
            VStack(alignment: .leading, spacing: 10) {
                FieldLabel("Land Area")

                // Manual entry (always available, works offline)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Enter manually")
                        .font(CarboneFont.label(11))
                        .foregroundColor(CarboneTheme.textMuted)
                    HStack(spacing: 10) {
                        TextField("0.0", text: $areaText)
                            .keyboardType(.decimalPad)
                            .fieldStyle()
                        Picker("Unit", selection: $unit) {
                            ForEach(AreaUnit.allCases) {
                                Text($0.rawValue).tag($0)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(CarboneTheme.forestMid)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(CarboneTheme.sandLight)
                        .cornerRadius(10)
                    }
                }

                // Divider
                HStack(spacing: 12) {
                    Rectangle().fill(CarboneTheme.border).frame(height: 1)
                    Text("or use map").font(CarboneFont.label(11)).foregroundColor(CarboneTheme.textMuted)
                    Rectangle().fill(CarboneTheme.border).frame(height: 1)
                }
                .padding(.vertical, 4)

                // Map-based area calculation
                Button {
                    showMapPicker = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "map.fill")
                            .font(.system(size: 13))
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Draw Boundaries on Map")
                                .font(CarboneFont.subheading(13))
                            Text("Auto-calculates area & fills location")
                                .font(CarboneFont.label(10))
                                .opacity(0.75)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11))
                            .opacity(0.6)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .background(CarboneTheme.forestMid)
                    .cornerRadius(12)
                }

                // Online-only notice
                HStack(spacing: 6) {
                    Image(systemName: "wifi")
                        .font(.system(size: 11))
                        .foregroundColor(CarboneTheme.goldWarm)
                    Text("Requires internet connection  ·  Offline drawing coming soon")
                        .font(CarboneFont.label(10))
                        .foregroundColor(CarboneTheme.textMuted)
                }
                .padding(.horizontal, 4)
                .padding(.top, 2)
                if !areaText.isEmpty {
                    Label("Area set: \(areaText) \(unit.rawValue)", systemImage: "checkmark.circle.fill")
                        .font(CarboneFont.label(11))
                        .foregroundColor(CarboneTheme.success)
                }
            }
            
            Divider()
            
            // Land Category
            VStack(alignment: .leading, spacing: 8) {
                FieldLabel("Project Category")
                Picker("Land Category", selection: $landCategory) {
                    ForEach(LandCategory.allCases) { cat in
                        Text(cat.icon + " " + cat.rawValue).tag(cat)
                    }
                }
                .pickerStyle(.menu)
                .tint(CarboneTheme.forestMid)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(CarboneTheme.sandLight)
                .cornerRadius(10)
                
                RateInfoRow(
                    label: "Base Rate:",
                    value: String(format: "%.2f tCO₂/ha/yr", landCategory.baseRate)
                )
            }
            
            // Farming Practice
            VStack(alignment: .leading, spacing: 8) {
                FieldLabel("Farming Practice")
                Picker("Practice", selection: $practice) {
                    ForEach(FarmingPractice.allCases) { p in
                        Text(p.icon + " " + p.rawValue).tag(p)
                    }
                }
                .pickerStyle(.menu)
                .tint(CarboneTheme.forestMid)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(CarboneTheme.sandLight)
                .cornerRadius(10)
                
                RateInfoRow(
                    label: "Multiplier:",
                    value: String(format: "×%.2f", practice.multiplier),
                    accent: CarboneTheme.goldWarm
                )
            }
        }
        .carboneCard()
    }
}

// MARK: - Step 3: Finance

struct FinanceStep: View {
    @EnvironmentObject var store: CarboneStore
    @Binding var creditTier: CreditTier
    @Binding var customPriceText: String
    @Binding var timeHorizon: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader("Finance & Timeline", subtitle: "Set your carbon pricing preferences")
            
            VStack(alignment: .leading, spacing: 6) {
                FieldLabel("Time Horizon (years)")
                Picker("Time Horizon", selection: $timeHorizon) {
                    ForEach([5, 7, 10, 15, 20, 25, 30], id: \.self) { yr in
                        Text("\(yr)").tag(yr)
                    }
                }
                .pickerStyle(.menu)
                .tint(CarboneTheme.forestMid)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(CarboneTheme.sandLight)
                .cornerRadius(10)
                Text("How many years will this project run?")
                    .font(CarboneFont.label(11))
                    .foregroundColor(CarboneTheme.textMuted)
            }
            
            Divider()
            
            VStack(alignment: .leading, spacing: 6) {
                FieldLabel("Carbon Price Tier")
                Picker("Tier", selection: $creditTier) {
                    ForEach(CreditTier.allCases) { tier in
                        Text(tier.rawValue).tag(tier)
                    }
                }
                .pickerStyle(.menu)
                .tint(CarboneTheme.forestMid)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(CarboneTheme.sandLight)
                .cornerRadius(10)
                
                if creditTier == .custom {
                    TextField("Enter custom \(store.currencySymbol)/tCO₂", text: $customPriceText)
                        .keyboardType(.decimalPad)
                        .fieldStyle()
                }
            }

            // Price tier reference cards
            VStack(spacing: 8) {
                ForEach(CreditTier.allCases.filter { $0 != .custom }, id: \.id) { tier in
                    HStack {
                        Circle()
                            .fill(tierColor(tier))
                            .frame(width: 8, height: 8)
                        Text(tier.rawValue)
                            .font(CarboneFont.body(13))
                            .foregroundColor(CarboneTheme.textSecondary)
                        Spacer()
                        Text("\(store.currencySymbol)\(Int(tier.pricePerTon(for: store.userCountry)))/tCO₂")
                            .font(CarboneFont.label(12))
                            .foregroundColor(CarboneTheme.textMuted)
                    }
                }
            }
            .carboneCard(padding: 14, corner: 12)
        }
        .carboneCard()
    }
    
    func tierColor(_ tier: CreditTier) -> Color {
        switch tier {
        case .gold:      return CarboneTheme.goldWarm
        case .verified:  return CarboneTheme.leafGreen
        case .voluntary: return CarboneTheme.mintAccent
        case .community: return CarboneTheme.textMuted
        case .custom:    return CarboneTheme.amber
        }
    }
}

// MARK: - Nav Buttons

private struct CalcNavButtons: View {
    @Binding var currentStep: CalcStep
    let canAdvance: Bool
    
    var body: some View {
        HStack(spacing: 14) {
            if currentStep.rawValue > 0 {
                Button {
                    withAnimation(.spring()) {
                        currentStep = CalcStep(rawValue: currentStep.rawValue - 1) ?? .projectInfo
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                    .font(CarboneFont.subheading(15))
                    .foregroundColor(CarboneTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(CarboneTheme.cardBG)
                    .cornerRadius(13)
                    .overlay(RoundedRectangle(cornerRadius: 13).stroke(CarboneTheme.border, lineWidth: 1))
                }
            }
            
            Button {
                withAnimation(.spring()) {
                    if let next = CalcStep(rawValue: currentStep.rawValue + 1) {
                        currentStep = next
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(currentStep == .finance ? "See Results" : "Continue")
                    Image(systemName: "chevron.right")
                }
                .font(CarboneFont.subheading(15))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(canAdvance ? CarboneTheme.forestMid : CarboneTheme.border)
                .cornerRadius(13)
            }
            .disabled(!canAdvance)
        }
    }
}

// MARK: - Saved Banner

private struct SavedBanner: View {
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(CarboneTheme.success)
            Text("Project saved to Dashboard")
                .font(CarboneFont.subheading(14))
                .foregroundColor(CarboneTheme.textPrimary)
        }
        .padding(14)
        .background(CarboneTheme.cardBG)
        .cornerRadius(14)
        .shadow(color: Color.black.opacity(0.12), radius: 10, y: 4)
        .padding(.horizontal, 24)
        .padding(.top, 56)
        .frame(maxWidth: .infinity, alignment: .center)
        .zIndex(99)
    }
}

// MARK: - Field Helpers

struct FieldLabel: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(CarboneFont.label(12))
            .foregroundColor(CarboneTheme.textSecondary)
    }
}

private struct RateInfoRow: View {
    let label: String
    let value: String
    var accent: Color = CarboneTheme.leafGreen
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "info.circle")
                .font(.caption)
                .foregroundColor(accent)
            Text(label)
                .font(CarboneFont.label(12))
                .foregroundColor(CarboneTheme.textMuted)
            Text(value)
                .font(CarboneFont.label(12))
                .foregroundColor(accent)
                .bold()
        }
    }
}

extension View {
    func fieldStyle() -> some View {
        self
            .font(CarboneFont.body(15))
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(CarboneTheme.sandLight)
            .cornerRadius(10)
    }
}
