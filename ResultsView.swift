import SwiftUI

// MARK: - Results View (embedded inside Calculator flow)

struct ResultsView: View {
    let result: CarbonResult
    let projectName: String
    let practice: FarmingPractice
    let onSave: () -> Void
    let onReset: () -> Void
    @EnvironmentObject var store: CarboneStore
    @State private var appear = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Section header
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(CarboneTheme.leafGreen.opacity(0.12))
                        .frame(width: 38, height: 38)
                    Image(systemName: "chart.bar.fill")
                        .foregroundColor(CarboneTheme.leafGreen)
                }
                Text("Carbon & Revenue Results")
                    .font(CarboneFont.heading(20))
                    .foregroundColor(CarboneTheme.textPrimary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // First row: area, base rate, rate with practice
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ResultMetricCard(
                    label: "Land Area",
                    value: String(format: "%.3f ha", result.areaHa),
                    icon: "square.dashed"
                )
                ResultMetricCard(
                    label: "Base Rate",
                    value: String(format: "%.3f", result.baseRate),
                    unit: "tCO₂/ha/yr",
                    icon: "chart.line.uptrend.xyaxis"
                )
                ResultMetricCard(
                    label: "Rate with Practice",
                    value: String(format: "%.3f", result.rateWithPractice),
                    unit: "tCO₂/ha/yr",
                    icon: "arrow.up.right"
                )
            }
            .opacity(appear ? 1 : 0)
            .offset(y: appear ? 0 : 12)
            .animation(.easeOut(duration: 0.5).delay(0.1), value: appear)
            
            // Second row: gross, verified, total
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ResultMetricCard(
                    label: "Gross Annual",
                    value: String(format: "%.2f", result.grossAnnual),
                    unit: "tCO₂/yr",
                    icon: "chart.bar",
                    dimmed: true
                )
                ResultMetricCard(
                    label: "Verified Annual",
                    value: String(format: "%.2f", result.verifiedAnnual),
                    unit: "tCO₂/yr",
                    icon: "checkmark.seal",
                    dimmed: true
                )
                ResultMetricCard(
                    label: "Total Credits (\(result.timeHorizon) yrs)",
                    value: String(format: "%.2f", result.totalCredits),
                    unit: "tCO₂",
                    icon: "calendar",
                    dimmed: true
                )
            }
            .opacity(appear ? 1 : 0)
            .offset(y: appear ? 0 : 12)
            .animation(.easeOut(duration: 0.5).delay(0.2), value: appear)
            
            // Price & Revenue (highlighted)
            HStack(spacing: 12) {
                GreenResultCard(
                    label: "Price per tCO₂",
                    value: "\(store.currencySymbol)\(priceFormatted)"
                )
                GreenResultCard(
                    label: "Estimated Revenue",
                    value: store.formatRevenue(result.estimatedRevenue)
                )
            }
            .opacity(appear ? 1 : 0)
            .offset(y: appear ? 0 : 12)
            .animation(.easeOut(duration: 0.5).delay(0.3), value: appear)
            
            // Revenue Summary Banner
            RevenueBanner(result: result, formattedRevenue: store.formatRevenue(result.estimatedRevenue))
                .opacity(appear ? 1 : 0)
                .offset(y: appear ? 0 : 12)
                .animation(.easeOut(duration: 0.5).delay(0.4), value: appear)
            
            // Bar chart
            CarbonBarChart(result: result)
                .opacity(appear ? 1 : 0)
                .animation(.easeOut(duration: 0.5).delay(0.5), value: appear)

            // Revenue area chart
            RevenueAreaChart(result: result)
                .opacity(appear ? 1 : 0)
                .animation(.easeOut(duration: 0.5).delay(0.52), value: appear)

            // Organic boost nudge
            if practice != .organic && practice != .agroecological && practice != .reforestation {
                OrganicBoostCard(currentPractice: practice)
                    .opacity(appear ? 1 : 0)
                    .animation(.easeOut(duration: 0.5).delay(0.54), value: appear)
            }
            
            // Disclaimer
            Text("Note: These are estimates using scientific sequestration rates and farming practice multipliers. Results are for planning purposes. Actual carbon credits will depend on verification and monitoring.")
                .font(CarboneFont.label(11))
                .foregroundColor(CarboneTheme.textMuted)
                .padding(12)
                .background(CarboneTheme.sandLight)
                .cornerRadius(10)
            
            // Action Buttons
            VStack(spacing: 12) {
                Button(action: onSave) {
                    Label("Create Project", systemImage: "checkmark.circle.fill")
                        .font(CarboneFont.subheading(16))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(CarboneTheme.forestMid)
                        .cornerRadius(14)
                }
                
                Button(action: onReset) {
                    Label("Reset Calculator", systemImage: "arrow.counterclockwise")
                        .font(CarboneFont.subheading(15))
                        .foregroundColor(CarboneTheme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(CarboneTheme.cardBG)
                        .cornerRadius(14)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(CarboneTheme.border, lineWidth: 1))
                }
            }
            .opacity(appear ? 1 : 0)
            .animation(.easeOut(duration: 0.5).delay(0.55), value: appear)
        }
        .onAppear {
            withAnimation { appear = true }
        }
    }
    
    private var priceFormatted: String {
        let price = result.pricePerTon
        if price >= 1000 { return String(format: "%.0f", price) }
        return String(format: "%.0f", price)
    }
}

// MARK: - Result Metric Card
private struct ResultMetricCard: View {
    let label: String
    let value: String
    var unit: String = ""
    let icon: String
    var dimmed: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(CarboneFont.label(10))
                .foregroundColor(CarboneTheme.textMuted)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
            HStack(alignment: .bottom, spacing: 2) {
                Text(value)
                    .font(CarboneFont.metric(16))
                    .foregroundColor(dimmed ? CarboneTheme.textSecondary : CarboneTheme.textPrimary)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
            }
            if !unit.isEmpty {
                Text(unit)
                    .font(CarboneFont.label(9))
                    .foregroundColor(CarboneTheme.textMuted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(dimmed ? CarboneTheme.sandLight : CarboneTheme.cardBG)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(CarboneTheme.border, lineWidth: 0.5)
        )
    }
}

// MARK: - Green Highlighted Card
private struct GreenResultCard: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(CarboneFont.label(12))
                .foregroundColor(CarboneTheme.leafGreen)
            Text(value)
                .font(CarboneFont.metric(24))
                .foregroundColor(CarboneTheme.textPrimary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(CarboneTheme.leafGreen.opacity(0.07))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(CarboneTheme.leafGreen.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - Revenue Banner
private struct RevenueBanner: View {
    let result: CarbonResult
    let formattedRevenue: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Estimated Revenue over \(result.timeHorizon) years")
                .font(CarboneFont.label(12))
                .foregroundColor(CarboneTheme.leafGreen)
            Text(formattedRevenue)
                .font(CarboneFont.metric(34))
                .foregroundColor(CarboneTheme.textPrimary)
            if result.estimatedRevenue > 0 {
                HStack(spacing: 5) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(CarboneTheme.success)
                    Text("Your project shows great revenue potential!")
                        .font(CarboneFont.body(13))
                        .foregroundColor(CarboneTheme.leafGreen)
                }
            } else {
                HStack(spacing: 5) {
                    Image(systemName: "arrow.up.circle")
                    Text("Enter your land area to see revenue potential")
                        .font(CarboneFont.body(13))
                        .foregroundColor(CarboneTheme.textMuted)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(CarboneTheme.leafGreen.opacity(0.07))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(CarboneTheme.leafGreen.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - Cumulative Credits Bar Chart
private struct CarbonBarChart: View {
    let result: CarbonResult

    private var years: [Int] { Array(1...max(result.timeHorizon, 1)) }

    var body: some View {
        guard result.verifiedAnnual > 0 else { return AnyView(EmptyView()) }
        let data = years.map { result.verifiedAnnual * Double($0) }
        let maxVal = data.max() ?? 1
        return AnyView(
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Cumulative Credits")
                        .font(CarboneFont.label(12))
                        .foregroundColor(CarboneTheme.textMuted)
                    Spacer()
                    Text("\(result.timeHorizon)-yr projection")
                        .font(CarboneFont.label(11))
                        .foregroundColor(CarboneTheme.textMuted.opacity(0.6))
                }
                HStack(alignment: .bottom, spacing: 5) {
                    ForEach(Array(data.enumerated()), id: \.0) { idx, val in
                        VStack(spacing: 4) {
                            let isLast = idx == data.count - 1
                            if isLast {
                                Text(String(format: "%.0f", val))
                                    .font(.system(size: 8, weight: .semibold))
                                    .foregroundColor(CarboneTheme.mintAccent)
                            }
                            RoundedRectangle(cornerRadius: 5)
                                .fill(
                                    isLast
                                        ? CarboneTheme.greenAccentGradient
                                        : LinearGradient(
                                            colors: [CarboneTheme.leafGreen.opacity(0.35 + 0.06 * Double(idx)),
                                                     CarboneTheme.leafGreen.opacity(0.55 + 0.04 * Double(idx))],
                                            startPoint: .bottom, endPoint: .top)
                                )
                                .frame(height: CGFloat(val / maxVal) * 88)
                            if (idx + 1) % 2 == 0 || idx == 0 || isLast {
                                Text("Y\(idx + 1)")
                                    .font(.system(size: 8))
                                    .foregroundColor(CarboneTheme.textMuted)
                            } else {
                                Text(" ").font(.system(size: 8))
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 130)
            }
            .padding(16)
            .background(CarboneTheme.cardBG)
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(CarboneTheme.border, lineWidth: 0.5))
        )
    }
}

// MARK: - Revenue Area Chart
private struct RevenueAreaChart: View {
    let result: CarbonResult
    @EnvironmentObject var store: CarboneStore

    var body: some View {
        guard result.estimatedRevenue > 0 else { return AnyView(EmptyView()) }
        let n = max(result.timeHorizon, 2)
        let annualRev = result.estimatedRevenue / Double(n)
        let revenues: [Double] = (1...n).map { annualRev * Double($0) }
        let maxRev = revenues.last ?? 1

        return AnyView(
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Revenue Projection")
                            .font(CarboneFont.label(12))
                            .foregroundColor(CarboneTheme.textMuted)
                        Text(store.formatRevenue(result.estimatedRevenue))
                            .font(CarboneFont.metric(22))
                            .foregroundColor(CarboneTheme.goldWarm)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("at Year \(n)")
                            .font(CarboneFont.label(11))
                            .foregroundColor(CarboneTheme.textMuted.opacity(0.6))
                        Text(store.currencySymbol + String(format: "%.0f", result.pricePerTon) + "/tCO₂")
                            .font(CarboneFont.label(12))
                            .foregroundColor(CarboneTheme.textMuted)
                    }
                }

                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height
                    let pts: [CGPoint] = revenues.enumerated().map { i, v in
                        CGPoint(
                            x: CGFloat(i) / CGFloat(revenues.count - 1) * w,
                            y: h - CGFloat(v / maxRev) * h
                        )
                    }

                    ZStack(alignment: .bottomLeading) {
                        // Grid lines
                        ForEach([0.25, 0.5, 0.75, 1.0], id: \.self) { frac in
                            Path { p in
                                let y = h - CGFloat(frac) * h
                                p.move(to: CGPoint(x: 0, y: y))
                                p.addLine(to: CGPoint(x: w, y: y))
                            }
                            .stroke(CarboneTheme.border.opacity(0.6), style: StrokeStyle(lineWidth: 0.5, dash: [4, 4]))
                        }

                        // Filled area
                        Path { p in
                            guard pts.count >= 2 else { return }
                            p.move(to: CGPoint(x: pts[0].x, y: h))
                            p.addLine(to: pts[0])
                            for i in 1..<pts.count {
                                let cp1 = CGPoint(x: (pts[i-1].x + pts[i].x) / 2, y: pts[i-1].y)
                                let cp2 = CGPoint(x: (pts[i-1].x + pts[i].x) / 2, y: pts[i].y)
                                p.addCurve(to: pts[i], control1: cp1, control2: cp2)
                            }
                            p.addLine(to: CGPoint(x: pts.last!.x, y: h))
                            p.closeSubpath()
                        }
                        .fill(
                            LinearGradient(
                                colors: [CarboneTheme.goldWarm.opacity(0.3), CarboneTheme.goldWarm.opacity(0.04)],
                                startPoint: .top, endPoint: .bottom)
                        )

                        // Stroke line
                        Path { p in
                            guard pts.count >= 2 else { return }
                            p.move(to: pts[0])
                            for i in 1..<pts.count {
                                let cp1 = CGPoint(x: (pts[i-1].x + pts[i].x) / 2, y: pts[i-1].y)
                                let cp2 = CGPoint(x: (pts[i-1].x + pts[i].x) / 2, y: pts[i].y)
                                p.addCurve(to: pts[i], control1: cp1, control2: cp2)
                            }
                        }
                        .stroke(CarboneTheme.goldWarm, style: StrokeStyle(lineWidth: 2, lineCap: .round))

                        // End dot
                        if let last = pts.last {
                            Circle()
                                .fill(CarboneTheme.goldWarm)
                                .frame(width: 8, height: 8)
                                .offset(x: last.x - 4, y: last.y - 4)
                        }
                    }
                }
                .frame(height: 100)

                // X-axis labels
                HStack {
                    Text("Year 1")
                    Spacer()
                    Text("Year \(n / 2)")
                    Spacer()
                    Text("Year \(n)")
                }
                .font(.system(size: 9))
                .foregroundColor(CarboneTheme.textMuted.opacity(0.7))
            }
            .padding(16)
            .background(CarboneTheme.cardBG)
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(CarboneTheme.goldWarm.opacity(0.2), lineWidth: 1))
        )
    }
}

// MARK: - Organic Boost Nudge Card
private struct OrganicBoostCard: View {
    let currentPractice: FarmingPractice
    @State private var show = false

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(CarboneTheme.leafGreen.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: "leaf.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(CarboneTheme.leafGreen)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Boost with Organic Farming")
                    .font(CarboneFont.subheading(13))
                    .foregroundColor(CarboneTheme.textPrimary)
                Text("Switch from \(currentPractice.rawValue) to Organic (×1.40) or Agroecological (×1.60) to earn up to \(Int((1.60 / currentPractice.multiplier - 1) * 100))% more credits and revenue.")
                    .font(CarboneFont.body(12))
                    .foregroundColor(CarboneTheme.textMuted)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .background(CarboneTheme.leafGreen.opacity(0.06))
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(CarboneTheme.leafGreen.opacity(0.25), lineWidth: 1))
    }
}
