import SwiftUI

// MARK: - Settings / Profile View
struct SettingsView: View {
    @EnvironmentObject var store: CarboneStore
    @AppStorage("carbone_username") private var savedUsername = ""
    @AppStorage("carbone_role")     private var savedRole     = ""
    @AppStorage("carbone_country")  private var savedCountry  = AppCountry.india.rawValue
    @AppStorage("carbone_onboarded") private var onboarded   = false

    @State private var appear         = false
    @State private var editingName    = false
    @State private var draftName      = ""
    @State private var showResetAlert = false
    @State private var showCountryPicker = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                CarboneTheme.sandLight.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        ProfileHero(
                            name: store.displayName,
                            role: store.userRole,
                            country: store.userCountry
                        )
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : -10)
                        .animation(.easeOut(duration: 0.5), value: appear)

                        // Stats summary
                        HStack(spacing: 12) {
                            ProfileStat(label: "Projects",   value: "\(store.projects.count)")
                            ProfileStat(label: "Credits/yr", value: String(format: "%.1f tCO₂", store.totalCredits))
                            ProfileStat(label: "Revenue",    value: store.formatRevenue(store.totalRevenue))
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .opacity(appear ? 1 : 0)
                        .animation(.easeOut(duration: 0.5).delay(0.1), value: appear)

                        // Preferences
                        VStack(spacing: 0) {
                            SectionHeader("Preferences", subtitle: "Personalise the app")
                                .padding(.horizontal, 20)
                                .padding(.top, 28)
                                .padding(.bottom, 12)

                            SettingsGroup {
                                // Name
                                SettingsRow(icon: "person.fill", label: "Display Name", iconColor: CarboneTheme.leafGreen) {
                                    if editingName {
                                        HStack(spacing: 8) {
                                            TextField("Name", text: $draftName)
                                                .font(CarboneFont.body(15))
                                                .foregroundColor(CarboneTheme.textPrimary)
                                                .autocorrectionDisabled()
                                            Button("Save") {
                                                let trimmed = draftName.trimmingCharacters(in: .whitespaces)
                                                if trimmed.count >= 2 {
                                                    savedUsername = trimmed
                                                    store.displayName = trimmed
                                                }
                                                editingName = false
                                            }
                                            .font(CarboneFont.subheading(13))
                                            .foregroundColor(CarboneTheme.forestMid)
                                        }
                                    } else {
                                        Button {
                                            draftName = store.displayName
                                            editingName = true
                                        } label: {
                                            HStack {
                                                Text(store.displayName.isEmpty ? "Set name" : store.displayName)
                                                    .font(CarboneFont.body(15))
                                                    .foregroundColor(CarboneTheme.textSecondary)
                                                Image(systemName: "pencil")
                                                    .font(.system(size: 12))
                                                    .foregroundColor(CarboneTheme.textMuted)
                                            }
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }

                                Divider().padding(.leading, 52)

                                // Country
                                SettingsRow(icon: "globe", label: "Region / Currency", iconColor: CarboneTheme.mintAccent) {
                                    Menu {
                                        ForEach(AppCountry.allCases) { country in
                                            Button {
                                                savedCountry = country.rawValue
                                                store.userCountry = country
                                            } label: {
                                                Label(
                                                    "\(country.rawValue) (\(country.currencyCode))",
                                                    systemImage: store.userCountry == country ? "checkmark" : "globe"
                                                )
                                            }
                                        }
                                    } label: {
                                        HStack(spacing: 4) {
                                            Text("\(store.userCountry.rawValue) · \(store.userCountry.currencyCode)")
                                                .font(CarboneFont.body(15))
                                                .foregroundColor(CarboneTheme.textSecondary)
                                            Image(systemName: "chevron.up.chevron.down")
                                                .font(.system(size: 10))
                                                .foregroundColor(CarboneTheme.textMuted)
                                        }
                                    }
                                }
                            }
                        }
                        .opacity(appear ? 1 : 0)
                        .animation(.easeOut(duration: 0.55).delay(0.15), value: appear)

                        // Data
                        VStack(spacing: 0) {
                            SectionHeader("Data", subtitle: "All stored locally on device")
                                .padding(.horizontal, 20)
                                .padding(.top, 28)
                                .padding(.bottom, 12)

                            SettingsGroup {
                                SettingsRow(icon: "externaldrive.fill", label: "Projects stored", iconColor: CarboneTheme.goldWarm) {
                                    Text("\(store.projects.count) on device")
                                        .font(CarboneFont.body(15))
                                        .foregroundColor(CarboneTheme.textMuted)
                                }

                                Divider().padding(.leading, 52)

                                SettingsRow(icon: "trash", label: "Clear all projects", iconColor: CarboneTheme.danger) {
                                    Button("Delete") {
                                        showResetAlert = true
                                    }
                                    .font(CarboneFont.body(15))
                                    .foregroundColor(CarboneTheme.danger)
                                }
                            }
                        }
                        .opacity(appear ? 1 : 0)
                        .animation(.easeOut(duration: 0.55).delay(0.2), value: appear)

                        // About
                        VStack(spacing: 0) {
                            SectionHeader("About", subtitle: nil)
                                .padding(.horizontal, 20)
                                .padding(.top, 28)
                                .padding(.bottom, 12)

                            SettingsGroup {
                                SettingsRow(icon: "leaf.fill", label: "Carbon Engine", iconColor: CarboneTheme.leafGreen) {
                                    Text("IPCC Tier-1 Defaults")
                                        .font(CarboneFont.body(15))
                                        .foregroundColor(CarboneTheme.textMuted)
                                }
                                Divider().padding(.leading, 52)
                                SettingsRow(icon: "wifi.slash", label: "Connectivity", iconColor: CarboneTheme.mintAccent) {
                                    Text("100% offline")
                                        .font(CarboneFont.body(15))
                                        .foregroundColor(CarboneTheme.textMuted)
                                }
                                Divider().padding(.leading, 52)
                                SettingsRow(icon: "info.circle", label: "Version", iconColor: CarboneTheme.textMuted) {
                                    Text("1.0  ·  Swift Playgrounds")
                                        .font(CarboneFont.body(15))
                                        .foregroundColor(CarboneTheme.textMuted)
                                }
                            }
                        }
                        .opacity(appear ? 1 : 0)
                        .animation(.easeOut(duration: 0.55).delay(0.25), value: appear)

                        // Future Scope
                        VStack(spacing: 0) {
                            SectionHeader("Future Scope", subtitle: "What's coming next")
                                .padding(.horizontal, 20)
                                .padding(.top, 28)
                                .padding(.bottom, 12)

                            FutureScopeCard()
                                .padding(.horizontal, 20)
                        }
                        .opacity(appear ? 1 : 0)
                        .animation(.easeOut(duration: 0.55).delay(0.3), value: appear)

                        Spacer().frame(height: 90)
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear { withAnimation(.easeOut(duration: 0.6)) { appear = true } }
            .alert("Clear all projects?", isPresented: $showResetAlert) {
                Button("Delete All", role: .destructive) {
                    store.projects = []
                    UserDefaults.standard.removeObject(forKey: "carbone_projects_v2")
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This cannot be undone. Your profile and settings will be kept.")
            }
        }
    }
}

// MARK: - Subviews
private struct ProfileHero: View {
    let name: String
    let role: String
    let country: AppCountry

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                LinearGradient(
                    colors: [CarboneTheme.forestDark, CarboneTheme.forestMid],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                VStack(spacing: 10) {
                    // Avatar
                    ZStack {
                        Circle()
                            .fill(CarboneTheme.leafGreen.opacity(0.2))
                            .frame(width: 72, height: 72)
                        Text(name.prefix(1).uppercased().isEmpty ? "C" : String(name.prefix(1).uppercased()))
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    Text(name.isEmpty ? "Carbone User" : name)
                        .font(.system(size: 22, weight: .bold, design: .serif))
                        .foregroundColor(.white)
                    HStack(spacing: 12) {
                        if !role.isEmpty {
                            Label(role, systemImage: "person.fill")
                                .font(CarboneFont.label(12))
                                .foregroundColor(CarboneTheme.textOnDarkSub)
                        }
                        Label("\(country.rawValue) · \(country.currencyCode)", systemImage: "globe")
                            .font(CarboneFont.label(12))
                            .foregroundColor(CarboneTheme.textOnDarkSub)
                    }
                }
                .padding(.vertical, 32)
            }
        }
    }
}

private struct ProfileStat: View {
    let label: String
    let value: String
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(CarboneTheme.textPrimary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(label)
                .font(CarboneFont.label(11))
                .foregroundColor(CarboneTheme.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
    }
}

private struct SettingsGroup<Content: View>: View {
    @ViewBuilder var content: () -> Content
    var body: some View {
        VStack(spacing: 0) {
            content()
        }
        .background(Color.white)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
        .padding(.horizontal, 20)
    }
}

private struct SettingsRow<Trailing: View>: View {
    let icon: String
    let label: String
    let iconColor: Color
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(iconColor.opacity(0.12))
                    .frame(width: 32, height: 32)
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(iconColor)
            }
            Text(label)
                .font(CarboneFont.body(15))
                .foregroundColor(CarboneTheme.textPrimary)
            Spacer()
            trailing()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
    }
}

// MARK: - Future Scope Card
private struct FutureScopeCard: View {
    private let items: [(String, String, String, Color)] = [
        ("link.circle.fill",    "Blockchain Credit Certificates",
         "Each verified carbon credit will be minted as a tamper-proof NFT on a public ledger, ensuring permanent, auditable ownership records.",
         Color(hex: "#6366F1")),
        ("wallet.pass.fill",    "On-Chain Wallet & Transfers",
         "Farmers will hold credits in a self-custody wallet. Buy, sell, or transfer credits peer-to-peer without intermediaries — gas fees covered by platform.",
         CarboneTheme.goldWarm),
        ("qrcode.viewfinder",   "Smart Contract Verification",
         "Verification milestones (baseline, monitoring, audit) trigger automatic smart-contract payouts to project owners — no delays, no manual settlement.",
         CarboneTheme.mintAccent),
        ("network",             "Decentralised Registry",
         "A public registry replaces closed-silo databases. Anyone can verify a credit's origin, vintage, and retirement status using only a QR code or project ID.",
         CarboneTheme.forestMid),
        ("chart.line.uptrend.xyaxis.circle.fill", "Live Market Price Feed",
         "Real-time carbon price feeds from global exchanges will power dynamic pricing, helping farmers decide the optimal time to list their credits.",
         CarboneTheme.leafGreen),
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Banner
            HStack(spacing: 12) {
                Image(systemName: "clock.badge.questionmark")
                    .font(.system(size: 18))
                    .foregroundColor(.white.opacity(0.85))
                VStack(alignment: .leading, spacing: 2) {
                    Text("COMING SOON")
                        .font(.system(size: 10, weight: .heavy))
                        .tracking(2)
                        .foregroundColor(.white.opacity(0.7))
                    Text("Blockchain-Powered Carbon Credits")
                        .font(CarboneFont.subheading(14))
                        .foregroundColor(.white)
                }
                Spacer()
            }
            .padding(16)
            .background(
                LinearGradient(
                    colors: [CarboneTheme.forestDark, Color(hex: "#1a2e3b")],
                    startPoint: .leading, endPoint: .trailing)
            )

            // Items
            VStack(spacing: 0) {
                ForEach(items, id: \.1) { icon, title, detail, color in
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(alignment: .top, spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 9)
                                    .fill(color.opacity(0.1))
                                    .frame(width: 34, height: 34)
                                Image(systemName: icon)
                                    .font(.system(size: 15))
                                    .foregroundColor(color)
                            }
                            .padding(.top, 2)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(title)
                                    .font(CarboneFont.subheading(13))
                                    .foregroundColor(CarboneTheme.textPrimary)
                                Text(detail)
                                    .font(CarboneFont.body(12))
                                    .foregroundColor(CarboneTheme.textMuted)
                                    .lineSpacing(2)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)

                        if title != items.last?.1 {
                            Divider().padding(.leading, 62)
                        }
                    }
                }
            }
            .background(Color.white)
        }
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
    }
}
