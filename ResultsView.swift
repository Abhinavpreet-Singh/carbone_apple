import SwiftUI

// MARK: - Results View (embedded inside Calculator flow)

struct ResultsView: View {
    let result: CarbonResult
    let projectName: String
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

// MARK: - Mini Bar Chart
private struct CarbonBarChart: View {
    let result: CarbonResult
    
    private var yearlyData: [Double] {
        guard result.verifiedAnnual > 0 else { return [] }
        return [1, 2, 3, 4, 5, 6, 7, 8, 9, 10].map { yr in
            result.verifiedAnnual * Double(yr)
        }
    }
    
    var body: some View {
        if !yearlyData.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                Text("Cumulative Credits (10 yr projection)")
                    .font(CarboneFont.label(12))
                    .foregroundColor(CarboneTheme.textMuted)
                
                HStack(alignment: .bottom, spacing: 8) {
                    let maxVal = yearlyData.max() ?? 1
                    ForEach(Array(yearlyData.enumerated()), id: \.0) { idx, val in
                        VStack(spacing: 4) {
                            Text(String(format: "%.0f", val))
                                .font(.system(size: 7))
                                .foregroundColor(CarboneTheme.textMuted)
                                .rotationEffect(.degrees(-30))
                            RoundedRectangle(cornerRadius: 4)
                                .fill(idx >= 7 ? CarboneTheme.greenAccentGradient : LinearGradient(colors: [CarboneTheme.leafGreen.opacity(0.5), CarboneTheme.leafGreen.opacity(0.6)], startPoint: .bottom, endPoint: .top))
                                .frame(height: CGFloat(val / maxVal) * 90)
                            Text("Y\(idx + 1)")
                                .font(.system(size: 9))
                                .foregroundColor(CarboneTheme.textMuted)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 120)
            }
            .carboneCard(padding: 16, corner: 14)
        }
    }
}
