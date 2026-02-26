import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var store: CarboneStore
    @Binding var activeTab: AppTab
    @State private var showDeleteAlert = false
    @State private var deleteOffsets: IndexSet = []
    @State private var appear = false
    @State private var selectedProject: CarbonProject? = nil
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                CarboneTheme.sandLight.ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // MARK: Header
                        DashboardHeader()
                            .opacity(appear ? 1 : 0)
                            .offset(y: appear ? 0 : -16)
                        
                        // MARK: Stats Row
                        StatsRow()
                            .environmentObject(store)
                            .opacity(appear ? 1 : 0)
                            .offset(y: appear ? 0 : 12)
                            .animation(.easeOut(duration: 0.6).delay(0.15), value: appear)
                        
                        // MARK: Projects
                        VStack(spacing: 16) {
                            HStack {
                                SectionHeader("My Projects", subtitle: "\(store.projects.count) active")
                                Spacer()
                                Button {
                                    withAnimation { activeTab = .calculator }
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: 26))
                                        .foregroundColor(CarboneTheme.forestMid)
                                }
                            }
                            .padding(.horizontal, 20)
                            
                            if store.projects.isEmpty {
                                EmptyProjectsCard {
                                    withAnimation { activeTab = .calculator }
                                }
                                .padding(.horizontal, 20)
                            } else {
                                ForEach(store.projects) { project in
                                    ProjectCard(project: project)
                                        .padding(.horizontal, 20)
                                        .onTapGesture {
                                            selectedProject = project
                                        }
                                }
                            }
                            
                            // Create New Card
                            Button {
                                withAnimation { activeTab = .calculator }
                            } label: {
                                CreateProjectCard()
                            }
                            .padding(.horizontal, 20)
                        }
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : 16)
                        .animation(.easeOut(duration: 0.6).delay(0.25), value: appear)
                        
                        // MARK: Impact Banner
                        ImpactBannerView()
                            .padding(.horizontal, 20)
                            .opacity(appear ? 1 : 0)
                            .animation(.easeOut(duration: 0.6).delay(0.35), value: appear)
                        
                        Spacer().frame(height: 80)
                    }
                    .padding(.top, 16)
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

// MARK: - Dashboard Header
private struct DashboardHeader: View {
    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("CARBONE")
                    .font(.system(size: 13, weight: .bold, design: .serif))
                    .tracking(4)
                    .foregroundColor(CarboneTheme.textMuted)
                Text("Farmer Dashboard")
                    .font(CarboneFont.heading(22))
                    .foregroundColor(CarboneTheme.textPrimary)
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(CarboneTheme.forestMid)
                    .frame(width: 42, height: 42)
                Text("F")
                    .font(CarboneFont.heading(18))
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Stats Row
private struct StatsRow: View {
    @EnvironmentObject var store: CarboneStore
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                DashStat(label: "Total Projects", value: "\(store.projects.count)", icon: "house.fill", iconColor: CarboneTheme.leafGreen)
                DashStat(label: "Total Credits", value: String(format: "%.0f", store.totalCredits * 10), icon: "leaf.fill", iconColor: CarboneTheme.mintAccent)
                DashStat(label: "Est. Revenue", value: revenueLabel, icon: "indianrupeesign.circle.fill", iconColor: CarboneTheme.goldWarm)
                DashStat(label: "Verified", value: "\(store.verifiedCount)", icon: "checkmark.seal.fill", iconColor: CarboneTheme.success)
            }
            .padding(.horizontal, 20)
        }
    }
    
    private var revenueLabel: String {
        let r = store.totalRevenue
        if r >= 100_000 { return String(format: "₹%.1fL", r / 100_000) }
        if r >= 1000    { return String(format: "₹%.0fK", r / 1000) }
        return String(format: "₹%.0f", r)
    }
}

private struct DashStat: View {
    let label: String
    let value: String
    let icon: String
    let iconColor: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.12))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 15))
                    .foregroundColor(iconColor)
            }
            Text(value)
                .font(CarboneFont.metric(24))
                .foregroundColor(CarboneTheme.textPrimary)
            Text(label)
                .font(CarboneFont.label(11))
                .foregroundColor(CarboneTheme.textMuted)
        }
        .frame(width: 140)
        .carboneCard(padding: 16, corner: 16)
    }
}

// MARK: - Project Card
struct ProjectCard: View {
    let project: CarbonProject
    
    private var result: CarbonResult { project.result }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Top dark bar
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(project.name)
                        .font(CarboneFont.subheading(16))
                        .foregroundColor(.white)
                    Spacer()
                    StatusBadge(status: project.status)
                }
                HStack(spacing: 8) {
                    Label(project.location, systemImage: "mappin.circle.fill")
                        .foregroundColor(CarboneTheme.textOnDarkSub)
                    Spacer()
                    Label(project.landCategory.icon + " " + shortCategory, systemImage: "")
                        .foregroundColor(CarboneTheme.textOnDarkSub)
                }
                .font(CarboneFont.label(12))
                
                HStack(spacing: 6) {
                    Image(systemName: "ruler")
                        .font(.caption2)
                    Text(String(format: "%.1f ha", project.areaHectares))
                        .font(CarboneFont.label(12))
                }
                .foregroundColor(CarboneTheme.textOnDarkSub)
            }
            .padding(18)
            .background(CarboneTheme.forestMid)
            
            // Bottom light area
            VStack(spacing: 14) {
                HStack(spacing: 12) {
                    MetricChip(
                        label: "Credits/Year",
                        value: String(format: "%.0f", result.verifiedAnnual)
                    )
                    MetricChip(
                        label: "Est. Revenue",
                        value: result.revenueLabel
                    )
                }
                
                // Progress bar
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Project Progress")
                            .font(CarboneFont.label(11))
                            .foregroundColor(CarboneTheme.textMuted)
                        Spacer()
                        Text("\(Int(project.progressPercent * 100))%")
                            .font(CarboneFont.label(11))
                            .foregroundColor(CarboneTheme.textPrimary)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(CarboneTheme.border)
                                .frame(height: 6)
                            RoundedRectangle(cornerRadius: 4)
                                .fill(CarboneTheme.greenAccentGradient)
                                .frame(width: geo.size.width * project.progressPercent, height: 6)
                        }
                    }
                    .frame(height: 6)
                }
                
                HStack {
                    Label("View Details", systemImage: "chart.bar.fill")
                        .font(CarboneFont.subheading(14))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(CarboneTheme.forestMid)
                        .cornerRadius(10)
                    Spacer()
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 18))
                        .foregroundColor(CarboneTheme.textMuted)
                }
            }
            .padding(18)
            .background(Color.white)
        }
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: Color.black.opacity(0.08), radius: 10, y: 4)
    }
    
    private var shortCategory: String {
        String(project.landCategory.rawValue.split(separator: "/").first ?? "Land")
            .trimmingCharacters(in: .whitespaces)
    }
}

// MARK: - Supporting Subviews
private struct StatusBadge: View {
    let status: ProjectStatus
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.icon)
            Text(status.rawValue)
        }
        .font(CarboneFont.label(11))
        .foregroundColor(status.color)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(status.color.opacity(0.15))
        .cornerRadius(20)
    }
}

private struct MetricChip: View {
    let label: String
    let value: String
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value)
                .font(CarboneFont.metric(20))
                .foregroundColor(CarboneTheme.textPrimary)
            Text(label)
                .font(CarboneFont.label(11))
                .foregroundColor(CarboneTheme.textMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(CarboneTheme.sandLight)
        .cornerRadius(12)
    }
}

private struct CreateProjectCard: View {
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(CarboneTheme.border)
                    .frame(width: 52, height: 52)
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(CarboneTheme.textMuted)
            }
            Text("Create New Project")
                .font(CarboneFont.subheading(15))
                .foregroundColor(CarboneTheme.textSecondary)
            Text("Start earning carbon credits today")
                .font(CarboneFont.label(12))
                .foregroundColor(CarboneTheme.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .stroke(CarboneTheme.border, style: StrokeStyle(lineWidth: 1.5, dash: [6]))
        )
        .background(CarboneTheme.cardBG.opacity(0.5).cornerRadius(18))
    }
}

private struct EmptyProjectsCard: View {
    let action: () -> Void
    var body: some View {
        VStack(spacing: 16) {
            Text("🌱")
                .font(.system(size: 48))
            Text("No projects yet")
                .font(CarboneFont.heading(18))
                .foregroundColor(CarboneTheme.textPrimary)
            Text("Add your first land parcel to start calculating carbon credit potential.")
                .font(CarboneFont.body(14))
                .foregroundColor(CarboneTheme.textMuted)
                .multilineTextAlignment(.center)
            Button(action: action) {
                Text("Create First Project")
                    .font(CarboneFont.subheading(15))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(CarboneTheme.forestMid)
                    .cornerRadius(12)
            }
        }
        .frame(maxWidth: .infinity)
        .carboneCard(padding: 28)
    }
}

// MARK: - Impact Banner
private struct ImpactBannerView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Text("🌍")
                    .font(.title2)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Your Climate Impact")
                        .font(CarboneFont.subheading(15))
                        .foregroundColor(.white)
                    Text("Every tonne sequestered counts")
                        .font(CarboneFont.label(11))
                        .foregroundColor(CarboneTheme.textOnDarkSub)
                }
            }
            HStack(spacing: 20) {
                ImpactPill(icon: "🌳", value: "47 trees", sub: "equivalent/year")
                ImpactPill(icon: "🚗", value: "12 cars", sub: "off road/year")
                ImpactPill(icon: "💧", value: "3 lakes", sub: "water saved")
            }
        }
        .padding(20)
        .background(CarboneTheme.forestMid)
        .cornerRadius(18)
    }
}

private struct ImpactPill: View {
    let icon: String
    let value: String
    let sub: String
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(icon + " " + value)
                .font(CarboneFont.subheading(13))
                .foregroundColor(.white)
            Text(sub)
                .font(CarboneFont.label(10))
                .foregroundColor(CarboneTheme.textOnDarkSub)
        }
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
                VStack(spacing: 20) {
                    // Hero
                    VStack(alignment: .leading, spacing: 8) {
                        StatusBadge(status: project.status)
                        Text(project.name)
                            .font(CarboneFont.display(28))
                            .foregroundColor(.white)
                        Label(project.location, systemImage: "mappin.circle.fill")
                            .font(CarboneFont.body(14))
                            .foregroundColor(CarboneTheme.textOnDarkSub)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(24)
                    .background(CarboneTheme.forestMid)
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                        DetailMetric(label: "Land Area", value: String(format: "%.2f ha", result.areaHa), icon: "square.dashed")
                        DetailMetric(label: "Base Rate", value: String(format: "%.3f tCO₂/ha/yr", result.baseRate), icon: "chart.line.uptrend.xyaxis")
                        DetailMetric(label: "Annual Credits", value: String(format: "%.2f tCO₂", result.verifiedAnnual), icon: "leaf.fill")
                        DetailMetric(label: "Total Credits", value: String(format: "%.1f tCO₂", result.totalCredits), icon: "calendar")
                        DetailMetric(label: "Price/tCO₂", value: "₹\(Int(result.pricePerTon))", icon: "indianrupeesign")
                        DetailMetric(label: "Est. Revenue", value: result.revenueLabel, icon: "banknote.fill", accent: CarboneTheme.goldWarm)
                    }
                    .padding(.horizontal, 20)
                    
                    // Delete
                    Button {
                        store.deleteProject(at: IndexSet(integer: store.projects.firstIndex(where: { $0.id == project.id }) ?? 0))
                        dismiss()
                    } label: {
                        Label("Delete Project", systemImage: "trash")
                            .font(CarboneFont.body(14))
                            .foregroundColor(CarboneTheme.danger)
                            .padding(.vertical, 12)
                    }
                    
                    Spacer().frame(height: 40)
                }
            }
            .ignoresSafeArea(edges: .top)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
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
