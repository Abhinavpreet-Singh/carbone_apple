import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var store: CarboneStore
    @Binding var activeTab: AppTab
    @State private var appear = false
    @State private var selectedProject: CarbonProject? = nil

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                CarboneTheme.sandLight.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Header — always visible
                        DashboardHeader()
                            .environmentObject(store)
                            .opacity(appear ? 1 : 0)
                            .offset(y: appear ? 0 : -12)
                            .animation(.easeOut(duration: 0.55), value: appear)

                        if store.projects.isEmpty {
                            DashboardEmptyState {
                                withAnimation { activeTab = .calculator }
                            }
                            .opacity(appear ? 1 : 0)
                            .offset(y: appear ? 0 : 20)
                            .animation(.easeOut(duration: 0.6).delay(0.15), value: appear)
                        } else {
                            VStack(spacing: 24) {
                                // Stats row
                                StatsRow()
                                    .environmentObject(store)
                                    .opacity(appear ? 1 : 0)
                                    .offset(y: appear ? 0 : 12)
                                    .animation(.easeOut(duration: 0.55).delay(0.1), value: appear)

                                // Projects
                                VStack(spacing: 14) {
                                    HStack {
                                        SectionHeader("Projects", subtitle: "\(store.projects.count) saved")
                                        Spacer()
                                        Button {
                                            withAnimation { activeTab = .calculator }
                                        } label: {
                                            Label("New", systemImage: "plus")
                                                .font(CarboneFont.label(13))
                                                .foregroundColor(CarboneTheme.forestMid)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 6)
                                                .background(CarboneTheme.forestMid.opacity(0.1))
                                                .cornerRadius(20)
                                        }
                                    }
                                    .padding(.horizontal, 20)

                                    ForEach(store.projects) { project in
                                        ProjectCard(project: project)
                                            .padding(.horizontal, 20)
                                            .onTapGesture { selectedProject = project }
                                    }
                                }
                                .opacity(appear ? 1 : 0)
                                .offset(y: appear ? 0 : 16)
                                .animation(.easeOut(duration: 0.6).delay(0.2), value: appear)
                            }
                            .padding(.top, 24)
                        }

                        Spacer().frame(height: 90)
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                withAnimation(.easeOut(duration: 0.7)) { appear = true }
            }
            .sheet(item: $selectedProject) { project in
                ProjectDetailSheet(project: project)
                    .environmentObject(store)
            }
        }
    }
}

// MARK: - Dashboard Empty State
struct DashboardEmptyState: View {
    let onAdd: () -> Void
    @State private var pulse = false

    var body: some View {
        VStack(spacing: 0) {
            // Illustration
            ZStack {
                Circle()
                    .fill(CarboneTheme.leafGreen.opacity(0.06))
                    .frame(width: 200, height: 200)
                    .scaleEffect(pulse ? 1.06 : 1.0)
                    .animation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true), value: pulse)
                Circle()
                    .fill(CarboneTheme.leafGreen.opacity(0.09))
                    .frame(width: 136, height: 136)
                Image(systemName: "square.on.square.dashed")
                    .font(.system(size: 44, weight: .ultraLight))
                    .foregroundColor(CarboneTheme.leafGreen.opacity(0.55))
            }
            .padding(.top, 48)

            VStack(spacing: 10) {
                Text("No projects yet")
                    .font(.system(size: 26, weight: .bold, design: .serif))
                    .foregroundColor(CarboneTheme.textPrimary)
                    .padding(.top, 28)

                Text("Add a land parcel to see its carbon\ncredit potential instantly.")
                    .font(CarboneFont.body(15))
                    .foregroundColor(CarboneTheme.textMuted)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
            }
            .padding(.horizontal, 36)

            Button(action: onAdd) {
                HStack(spacing: 9) {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .semibold))
                    Text("Estimate My First Project")
                        .font(CarboneFont.subheading(15))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 28)
                .padding(.vertical, 15)
                .background(CarboneTheme.forestMid)
                .cornerRadius(14)
                .shadow(color: CarboneTheme.forestMid.opacity(0.25), radius: 8, y: 4)
            }
            .padding(.top, 32)

            // Feature pills
            HStack(spacing: 24) {
                FeatureMark(icon: "wifi.slash", label: "Offline")
                FeatureMark(icon: "lock.fill",  label: "On-Device")
                FeatureMark(icon: "leaf.fill",  label: "IPCC Science")
            }
            .padding(.top, 36)
            .padding(.bottom, 24)
        }
        .onAppear { pulse = true }
    }
}

private struct FeatureMark: View {
    let icon: String
    let label: String
    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(CarboneTheme.leafGreen.opacity(0.65))
            Text(label)
                .font(CarboneFont.label(10))
                .foregroundColor(CarboneTheme.textMuted)
        }
    }
}

// MARK: - Dashboard Header
private struct DashboardHeader: View {
    @EnvironmentObject var store: CarboneStore

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(greeting)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(CarboneTheme.textMuted)
            Text(store.displayName.isEmpty ? "Dashboard" : store.displayName)
                .font(.system(size: 26, weight: .bold, design: .serif))
                .foregroundColor(CarboneTheme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 22)
        .padding(.top, 20)
        .padding(.bottom, 14)
    }

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        if h < 12 { return "Good morning" }
        if h < 17 { return "Good afternoon" }
        return "Good evening"
    }
}

// MARK: - Stats Row (only when projects exist)
private struct StatsRow: View {
    @EnvironmentObject var store: CarboneStore

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                DashStat(label: "Projects",     value: "\(store.projects.count)",                               icon: "square.stack.fill",         iconColor: CarboneTheme.leafGreen)
                DashStat(label: "Credits / yr", value: String(format: "%.1f tCO₂", store.totalCredits),        icon: "leaf.fill",                 iconColor: CarboneTheme.mintAccent)
                DashStat(label: "Est. Revenue", value: revenueLabel,                                            icon: "indianrupeesign.circle.fill", iconColor: CarboneTheme.goldWarm)
            }
            .padding(.horizontal, 20)
        }
    }

    private var revenueLabel: String {
        let r = store.totalRevenue
        if r >= 100_000 { return String(format: "₹%.1fL", r / 100_000) }
        if r >= 1_000   { return String(format: "₹%.0fK", r / 1_000) }
        return String(format: "₹%.0f", r)
    }
}

private struct DashStat: View {
    let label: String
    let value: String
    let icon: String
    let iconColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.1))
                    .frame(width: 34, height: 34)
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(iconColor)
            }
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(CarboneTheme.textPrimary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(label)
                .font(CarboneFont.label(11))
                .foregroundColor(CarboneTheme.textMuted)
        }
        .frame(width: 130)
        .padding(16)
        .background(CarboneTheme.cardBG)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 6, y: 2)
    }
}

// MARK: - Project Card (no status badge, no progress bar)
struct ProjectCard: View {
    let project: CarbonProject
    private var result: CarbonResult { project.result }

    var body: some View {
        VStack(spacing: 0) {
            // Dark header band
            VStack(alignment: .leading, spacing: 10) {
                Text(project.name)
                    .font(CarboneFont.subheading(16))
                    .foregroundColor(.white)
                    .lineLimit(1)

                HStack(spacing: 14) {
                    Label(project.location, systemImage: "mappin.circle.fill")
                    Spacer()
                    HStack(spacing: 5) {
                        Image(systemName: "ruler")
                        Text(String(format: "%.1f ha", project.areaHectares))
                    }
                }
                .font(CarboneFont.label(12))
                .foregroundColor(CarboneTheme.textOnDarkSub)

                Text(project.landCategory.rawValue)
                    .font(CarboneFont.label(11))
                    .foregroundColor(CarboneTheme.mintAccent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(CarboneTheme.mintAccent.opacity(0.12))
                    .cornerRadius(20)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(CarboneTheme.forestMid)

            // Light metrics band
            HStack(spacing: 12) {
                MetricChip(
                    label: "Credits / Year",
                    value: String(format: "%.1f tCO₂", result.verifiedAnnual)
                )
                MetricChip(
                    label: "Est. Revenue",
                    value: result.revenueLabel
                )
            }
            .padding(16)
            .background(Color.white)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.black.opacity(0.07), radius: 8, y: 3)
    }
}

private struct MetricChip: View {
    let label: String
    let value: String
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(CarboneTheme.textPrimary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(label)
                .font(CarboneFont.label(11))
                .foregroundColor(CarboneTheme.textMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(CarboneTheme.sandLight)
        .cornerRadius(10)
    }
}

// MARK: - Project Detail Sheet
struct ProjectDetailSheet: View {
    let project: CarbonProject
    @EnvironmentObject var store: CarboneStore
    @Environment(\.dismiss) var dismiss

    var result: CarbonResult { project.result }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    // Hero
                    VStack(alignment: .leading, spacing: 10) {
                        Text(project.name)
                            .font(.system(size: 24, weight: .bold, design: .serif))
                            .foregroundColor(.white)
                        HStack(spacing: 14) {
                            Label(project.location, systemImage: "mappin.circle.fill")
                            Spacer()
                            HStack(spacing: 5) {
                                Image(systemName: "ruler")
                                Text(String(format: "%.2f ha", project.areaHectares))
                            }
                        }
                        .font(CarboneFont.label(13))
                        .foregroundColor(CarboneTheme.textOnDarkSub)
                        Text(project.landCategory.rawValue)
                            .font(CarboneFont.label(11))
                            .foregroundColor(CarboneTheme.mintAccent)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(CarboneTheme.mintAccent.opacity(0.12))
                            .cornerRadius(20)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(24)
                    .background(CarboneTheme.forestMid)

                    LazyVGrid(
                        columns: [GridItem(.flexible()), GridItem(.flexible())],
                        spacing: 12
                    ) {
                        DetailMetric(label: "Annual Credits",  value: String(format: "%.2f tCO₂/yr", result.verifiedAnnual),    icon: "leaf.fill")
                        DetailMetric(label: "Total Credits",   value: String(format: "%.1f tCO₂", result.totalCredits),          icon: "calendar")
                        DetailMetric(label: "Rate",            value: String(format: "%.3f tCO₂/ha/yr", result.rateWithPractice), icon: "chart.line.uptrend.xyaxis")
                        DetailMetric(label: "Carbon Price",    value: "₹\(Int(result.pricePerTon))/tCO₂",                       icon: "indianrupeesign")
                        DetailMetric(label: "Est. Revenue",    value: result.revenueLabel,                                        icon: "banknote.fill", accent: CarboneTheme.goldWarm)
                        DetailMetric(label: "Time Horizon",    value: "\(result.timeHorizon) years",                             icon: "clock")
                    }
                    .padding(20)

                    Divider().padding(.horizontal, 20)

                    Button {
                        if let idx = store.projects.firstIndex(where: { $0.id == project.id }) {
                            store.deleteProject(at: IndexSet(integer: idx))
                        }
                        dismiss()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "trash")
                            Text("Remove Project")
                        }
                        .font(CarboneFont.body(14))
                        .foregroundColor(CarboneTheme.danger)
                        .padding(.vertical, 16)
                    }

                    Spacer().frame(height: 40)
                }
            }
            .ignoresSafeArea(edges: .top)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(CarboneFont.subheading(15))
                        .foregroundColor(CarboneTheme.forestMid)
                }
            }
        }
    }
}

private struct DetailMetric: View {
    let label: String
    let value: String
    let icon: String
    var accent: Color = CarboneTheme.leafGreen
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(accent)
            Text(value)
                .font(CarboneFont.metric(18))
                .foregroundColor(CarboneTheme.textPrimary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(label)
                .font(CarboneFont.label(11))
                .foregroundColor(CarboneTheme.textMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .carboneCard(padding: 16, corner: 14)
    }
}
