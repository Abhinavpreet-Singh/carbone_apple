<p align="center">
  <img src="https://img.shields.io/badge/Swift-6.0-orange?logo=swift&logoColor=white" alt="Swift 6.0" />
  <img src="https://img.shields.io/badge/SwiftUI-iOS%2016+-blue?logo=apple&logoColor=white" alt="SwiftUI" />
  <img src="https://img.shields.io/badge/Platform-Swift%20Playgrounds-green?logo=apple&logoColor=white" alt="Swift Playgrounds" />
  <img src="https://img.shields.io/badge/Dependencies-Zero-brightgreen" alt="Zero Dependencies" />
  <img src="https://img.shields.io/badge/License-MIT-yellow" alt="MIT License" />
</p>

<h1 align="center">🌿  C A R B O N E</h1>
<h3 align="center">Carbon Credit Estimator — Where Carbon Meets Sustainable Growth</h3>

<p align="center">
  <b>Estimate · Visualize · Act</b><br/>
  <i>Offline-first · Scientific · Free</i>
</p>

---

## 📖 Table of Contents

- [About](#-about)
- [Key Features](#-key-features)
- [App Flow](#-app-flow)
- [Calculation Methodology (IPCC Tier-1)](#-calculation-methodology-ipcc-tier-1)
- [Data Reference Tables](#-data-reference-tables)
- [Tech Stack](#-tech-stack)
- [Architecture](#-architecture)
- [UN Guidelines & International References](#-un-guidelines--international-references)
- [Future Scope — Blockchain & Beyond](#-future-scope--blockchain--beyond)
- [Getting Started](#-getting-started)
- [Project Structure](#-project-structure)
- [License](#-license)
- [Acknowledgements](#-acknowledgements)

---

## 🌍 About

**CARBONE** is a fully offline, on-device carbon credit estimation app built with Swift Playgrounds for **iOS 16+** (iPhone & iPad). It empowers **farmers, NGOs, researchers, students, and land owners** to estimate carbon sequestration potential, calculate revenue from carbon credit markets, and learn about the global carbon economy — all without an internet connection.

The app uses **IPCC Tier-1 emission factors** as its scientific backbone, providing transparent, peer-reviewed calculation defaults. It supports **5 countries / regions**, **6 land categories**, **5 farming practices**, **8 area units** (including regional South Asian units like bigha, guntha, kanal), and **5 credit tiers** mapped to real-world carbon market benchmarks.

### 💡 The IDEA

> **I** — *Inform*: Educate users about carbon credits, sequestration science, and global markets through an offline knowledge base.
>
> **D** — *Demonstrate*: Show real revenue potential using IPCC-backed calculations with interactive charts and projections.
>
> **E** — *Empower*: Give smallholder farmers and land communities the tools to understand their land's carbon value.
>
> **A** — *Act*: Bridge the gap between estimation and action through verified credit tiers, market data, and a future blockchain layer.

---

## ✨ Key Features

### 🏠 Dashboard
- Time-of-day personalized greeting
- Portfolio overview with total credits, project count, and estimated revenue
- **Currency switcher** — toggle between ₹ INR, $ USD, € EUR, £ GBP on the fly
- **Portfolio bar chart** — visual comparison of all projects' credit output
- **Organic promo card** — smart nudge when no projects use organic/agroecological practices (1.40× multiplier badge)
- **Context-menu project management** — long-press any project card to Edit or Delete
- Full **project detail sheet** with 6-metric grid, edit form, and delete confirmation

### 🧮 Calculator (4-Step Wizard)
- **Step 1 — Project Info**: Name and location (with validation)
- **Step 2 — Land Details**: Area input (8 units), interactive **MapKit polygon drawing** with spherical Shoelace area calculation, land category picker (6 types), farming practice picker (5 types)
- **Step 3 — Finance**: Time horizon (5–30 years), credit tier selection with live price reference cards, custom pricing option
- **Step 4 — Results**: Full breakdown with charts
- **Live preview card** updates as you type — see verified tCO₂/yr and estimated revenue in real time
- Auto-save, banner confirmation, and redirect to Dashboard

### 📊 Results & Charts
- **6-metric breakdown grid**: Land area (ha), base rate, rate with practice, gross annual, verified annual, total credits
- **Revenue area chart**: Smooth Bézier-curve projection of cumulative revenue over time
- **Cumulative credits bar chart**: Year-by-year carbon credit accumulation with gradient bars
- **Organic boost card**: Shows potential % uplift from switching to organic/agroecological practices
- Scientific disclaimer and credit creation actions

### 📚 Learn (Offline Knowledge Base)
- 8 educational cards covering Basics, Science, Markets, Farming, Process, Wetlands, Access
- **Organic Spotlight Banner** with full farming practice multiplier comparison table
- Search bar with quick-filter tags
- Auto-rotating **Carbon Fact Carousel** (8 global facts, 3.5s interval)
- Every card expands into a detail sheet with **key takeaways**

### 📈 Market Hub
- **Market Overview** — Compliance vs. Voluntary markets (EU ETS, India CCTS, UK ETS, Gold Standard, Verra VCS, ACR)
- **How to Earn Credits** — 5-step visual timeline: Estimate → Aggregator → Verification → Register → Sell
- **Carbon Exchanges** — 6 exchange profiles with regions, types, and price ranges
- **Global Prices** — Grid of all supported countries with flag emojis, currencies, and active-country highlighting
- Quick fact bar: **$2B+ VCM value**, **140+ countries active**, **~7B tCO₂ offset**

### 🗺️ MapKit Integration
- Full `MKMapView` via `UIViewRepresentable`
- Tap-to-place pins as polygon vertices
- Green polygon overlay drawn at ≥3 pins
- **Spherical Shoelace formula** for accurate area calculation in hectares
- Reverse geocoding of first pin to auto-fill project location
- Numbered pin annotations with Undo/Clear controls

### 🎨 Onboarding Experience
- **Cinematic splash** — 3.2-second animated sequence with leaf spring animation, shimmer sweep wordmark, and gradient backdrop
- **3-step onboarding**: Name → Country/Region → Role
- **4-step tutorial carousel** with skip option, per-step color theming, and spring transitions
- Progress persistence via `@AppStorage` — returning users skip directly to the app

### ✏️ Project Management
- **Edit projects** — modify name, location, area, unit, category, practice, tier, time horizon
- **Delete projects** — with confirmation dialog
- **Persistent storage** — all data encoded to JSON in UserDefaults

---

## 🔄 App Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                       CARBONE App Flow                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌─────────┐    ┌────────────┐    ┌──────────┐    ┌─────────┐  │
│  │  Splash  │───▶│ Onboarding │───▶│ Tutorial │───▶│   App   │  │
│  │  (3.2s)  │    │  (3 steps) │    │ (4 steps)│    │ (4 tabs)│  │
│  └─────────┘    └────────────┘    └──────────┘    └─────────┘  │
│       │                                                │        │
│       │  returning user (name exists)                  │        │
│       └────────────────────────────────────────────────┘        │
│                                                                 │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │                    Main Tab Bar                           │   │
│  ├──────────┬────────────┬──────────┬───────────────────────┤   │
│  │Dashboard │ Calculator │  Learn   │       Market          │   │
│  │  🏠      │    🌿      │   📚     │        📈             │   │
│  └──────────┴────────────┴──────────┴───────────────────────┘   │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## 🔬 Calculation Methodology (IPCC Tier-1)

CARBONE uses the **IPCC Tier-1 approach** for carbon sequestration estimation — the internationally recognized default methodology from the Intergovernmental Panel on Climate Change.

### Formula Pipeline

```
1.  areaHa          = areaValue × AreaUnit.conversionFactor     → hectares
2.  baseRate         = LandCategory.baseRate                     → tCO₂/ha/yr (IPCC Tier-1)
3.  rateWithPractice = baseRate × FarmingPractice.multiplier     → adjusted tCO₂/ha/yr
4.  grossAnnual      = areaHa × rateWithPractice                → tCO₂/yr
5.  verifiedAnnual   = grossAnnual × 0.85                       → 15% verification buffer
6.  totalCredits     = verifiedAnnual × timeHorizon              → total tCO₂
7.  pricePerTon      = CreditTier.price(for: country)           → local currency / tCO₂
8.  estimatedRevenue = totalCredits × pricePerTon               → total revenue
```

### Key Constants

| Parameter | Value | Source |
|-----------|-------|--------|
| Verification Buffer | **0.85** (15% deduction) | Industry standard buffer pool for permanence risk |
| Time Horizons | 5, 7, 10, 15, 20, 25, 30 years | Aligned with NDC commitment periods |
| Default Buffers | 15% | IPCC Good Practice Guidance, Gold Standard buffer |

### Worked Example

> **10 hectares** of **Cropland** with **Organic** practice, **Gold Standard** tier, **India**, **10-year** horizon:
>
> $$\text{Base Rate} = 0.30 \; \text{tCO₂/ha/yr}$$
> $$\text{With Organic} = 0.30 \times 1.40 = 0.42 \; \text{tCO₂/ha/yr}$$
> $$\text{Gross Annual} = 10 \times 0.42 = 4.20 \; \text{tCO₂/yr}$$
> $$\text{Verified Annual} = 4.20 \times 0.85 = 3.57 \; \text{tCO₂/yr}$$
> $$\text{Total Credits} = 3.57 \times 10 = 35.70 \; \text{tCO₂}$$
> $$\text{Revenue} = 35.70 \times ₹2{,}600 = ₹92{,}820$$

---

## 📋 Data Reference Tables

### Land Categories (IPCC Tier-1 Base Rates)

| Category | Icon | Base Rate (tCO₂/ha/yr) | Description |
|----------|------|----------------------|-------------|
| Cropland / Agriculture | 🌾 | 0.30 | Conventional agricultural land |
| Agroforestry | 🌳 | 2.60 | Trees integrated with crops/livestock |
| Grassland / Pasture | 🌿 | 0.50 | Managed grasslands and pastures |
| Wetland / Mangrove | 🌊 | 6.20 | Highest sequestration — blue carbon |
| Degraded Land | 🏜️ | 1.80 | Restored degraded/barren land |
| Community Forest | 🏕️ | 3.50 | Community-managed forest land |

### Farming Practice Multipliers

| Practice | Icon | Multiplier | Impact |
|----------|------|-----------|--------|
| Conventional | 🔧 | ×1.00 | Baseline — standard practices |
| No-Till / Conservation | 🌱 | ×1.25 | +25% — reduced soil disturbance |
| **Organic** | ♻️ | **×1.40** | **+40% — recommended for maximum benefit** |
| Agroecological | 🌍 | ×1.60 | +60% — holistic ecosystem approach |
| Reforestation | 🌲 | ×2.00 | +100% — highest potential (tree planting) |

### Credit Tiers & Pricing

| Tier | India (₹) | USA ($) | EU (€) | UK (£) |
|------|----------|---------|--------|--------|
| Gold Standard | ₹2,600 | $30 | €65 | £55 |
| Verified Carbon (Verra VCS) | ₹1,300 | $15 | €30 | £25 |
| Voluntary Market | ₹650 | $8 | €15 | £12 |
| Community Registry | ₹400 | $5 | €8 | £6 |
| Custom Price | User-defined | User-defined | User-defined | User-defined |

### Area Units

| Unit | Conversion to Hectares | Region |
|------|----------------------|--------|
| Hectares (ha) | 1.0 | International |
| Acres | ×0.404686 | US / UK |
| km² | ×100.0 | International |
| m² | ×0.0001 | International |
| sq ft | ×0.0000929030 | US |
| Bigha | ×0.2023 | UP / Bihar (India) |
| Guntha | ×0.010117 | Maharashtra / Karnataka (India) |
| Kanal | ×0.050586 | Punjab / Kashmir (India) |

### Supported Countries & Currencies

| Country | Flag | Currency | Symbol | Default Price/tCO₂ | Lakh Format |
|---------|------|----------|--------|-------------------|-------------|
| India | 🇮🇳 | INR | ₹ | ₹1,200 | ✅ |
| United States | 🇺🇸 | USD | $ | $15 | ❌ |
| European Union | 🇪🇺 | EUR | € | €58 | ❌ |
| United Kingdom | 🇬🇧 | GBP | £ | £45 | ❌ |
| Other / Global | 🌍 | USD | $ | $15 | ❌ |

---

## 🛠️ Tech Stack

| Layer | Technology | Details |
|-------|-----------|---------|
| **Language** | Swift 6.0 | Strict concurrency, `@MainActor`, `Sendable` |
| **UI Framework** | SwiftUI | Declarative, component-based design |
| **Platform** | iOS 16.0+ | iPhone + iPad (portrait and landscape) |
| **IDE** | Swift Playgrounds | Single `.swiftpm` App Playground package |
| **Maps** | MapKit | `MKMapView` via `UIViewRepresentable` |
| **Persistence** | UserDefaults | JSON-encoded `Codable` models |
| **Concurrency** | Swift 6 Actors | `@MainActor` on `CarboneStore` |
| **Dependencies** | **Zero** | No SPM packages — 100% Apple frameworks |
| **Networking** | **None** | Fully offline — no API calls |
| **Charts** | Custom SwiftUI | Hand-built bar charts, area charts, Bézier curves |
| **Design System** | Custom Theme | `CarboneTheme` (forest palette) + `CarboneFont` |

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    MyApp (Entry Point)                   │
│           CarboneStore injected as EnvironmentObject     │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  ContentView ─── AppPhase routing                       │
│     ├── SplashView          (3.2s cinematic intro)      │
│     ├── OnboardingView      (name → country → role)     │
│     ├── TutorialView        (4-step carousel)           │
│     └── MainTabView         (4-tab NavigationStack)     │
│           ├── DashboardView                             │
│           │     ├── CurrencyPickerSheet                 │
│           │     ├── ProjectDetailSheet                  │
│           │     └── EditProjectSheet                    │
│           ├── CalculatorView (4-step wizard)            │
│           │     ├── MapPickerView (MapKit)              │
│           │     └── ResultsView                         │
│           │           ├── CarbonBarChart                │
│           │           └── RevenueAreaChart              │
│           ├── LearnView                                 │
│           │     └── LearnDetailSheet                    │
│           └── MarketView (Hub)                          │
│                 ├── MarketOverviewView                  │
│                 ├── HowToEarnView                       │
│                 ├── ExchangesDetailView                 │
│                 └── GlobalPricesView                    │
│                                                         │
├─────────────────────────────────────────────────────────┤
│  Models.swift                                           │
│     ├── LandCategory, FarmingPractice, AreaUnit         │
│     ├── CreditTier, ProjectStatus, AppCountry, UserRole │
│     ├── CarbonProject, CarbonResult                     │
│     ├── CarboneCalculator (static compute)              │
│     └── CarboneStore (@MainActor ObservableObject)      │
├─────────────────────────────────────────────────────────┤
│  Theme.swift                                            │
│     ├── CarboneTheme (color palette)                    │
│     ├── CarboneFont (typography)                        │
│     └── Reusable modifiers & components                 │
└─────────────────────────────────────────────────────────┘
```

**Design Pattern:** MVVM-lite with `CarboneStore` as a shared ViewModel / data store. Views observe the store via `@EnvironmentObject` and call mutation methods directly.

**Persistence:** Projects (`CarbonProject[]`) are JSON-encoded and stored in `UserDefaults` under the key `carbone_projects_v2`. All mutations go through `CarboneStore` which handles encode → save → decode → load.

---

## 🇺🇳 UN Guidelines & International References

CARBONE is designed with alignment to the following international frameworks and scientific standards:

### IPCC (Intergovernmental Panel on Climate Change)
- **IPCC Tier-1 Emission Factors** — Default sequestration rates for land categories are sourced from IPCC Guidelines for National Greenhouse Gas Inventories (2006, refined 2019).
- **IPCC Good Practice Guidance** — The 15% verification buffer aligns with IPCC recommendations for uncertainty management in carbon accounting.
- **IPCC AR6 (2021–2023)** — Sixth Assessment Report underscoring the critical role of land-based carbon sinks in limiting warming to 1.5°C.

### Paris Agreement (2015)
- **Article 6** — Establishes international carbon market mechanisms. CARBONE's credit tiers (Gold Standard, Verra VCS, Voluntary Market) reflect the Article 6.2 (bilateral) and Article 6.4 (centralized) market pathways.
- **Nationally Determined Contributions (NDCs)** — The app's time horizons (5–30 years) align with NDC commitment and review cycles. Multi-country pricing reflects diverse national carbon pricing mechanisms.

### United Nations Sustainable Development Goals (SDGs)
| SDG | Relevance to CARBONE |
|-----|---------------------|
| **SDG 13** — Climate Action | Core mission — estimating and promoting carbon sequestration |
| **SDG 15** — Life on Land | Land category support for forests, agroforestry, degraded land restoration |
| **SDG 2** — Zero Hunger | Organic farming promotion with scientific multiplier data |
| **SDG 14** — Life Below Water | Wetland/mangrove category with highest sequestration rates (6.2 tCO₂/ha/yr) |
| **SDG 12** — Responsible Consumption | Educational content on sustainable land management practices |
| **SDG 1** — No Poverty | Revenue estimation empowers smallholder farmers to access carbon markets |
| **SDG 10** — Reduced Inequalities | Offline-first design ensures rural/low-connectivity access |
| **SDG 4** — Quality Education | 8-topic offline knowledge base demystifying carbon markets |

### UNFCCC & Carbon Market Standards
- **Gold Standard** — Premium voluntary credit standard with sustainable development co-benefits
- **Verra VCS (Verified Carbon Standard)** — World's largest voluntary carbon credit program
- **American Carbon Registry (ACR)** — Oldest private voluntary carbon offset program
- **EU ETS (Emissions Trading System)** — World's largest cap-and-trade compliance market
- **UK ETS** — Post-Brexit emissions trading system
- **India CCTS (Carbon Credit Trading Scheme)** — India's developing compliance carbon market (Bureau of Energy Efficiency)

### REDD+ Framework
- Reducing Emissions from Deforestation and Forest Degradation — CARBONE's Community Forest category and Reforestation practice multiplier (×2.00) support REDD+ aligned calculations.

---

## 🔮 Future Scope — Blockchain & Beyond

CARBONE is designed as the **offline estimation layer** of a larger vision — a fully decentralized, blockchain-powered carbon credit lifecycle platform.

### Phase 1 — Current (Offline Estimator) ✅
- IPCC Tier-1 calculations
- Multi-country support
- On-device persistence
- Educational content

### Phase 2 — Blockchain Integration (Planned)

| Feature | Description | Technology |
|---------|-------------|-----------|
| 🔐 **Blockchain Credit Certificates** | Each verified carbon credit minted as a tamper-proof NFT on a public ledger for permanent, auditable ownership records | ERC-721 / Polygon |
| 💰 **On-Chain Wallet & Transfers** | Self-custody wallet for farmers. Buy, sell, or transfer credits peer-to-peer without intermediaries — gas fees covered by platform | Smart Wallet SDK |
| ⚡ **Smart Contract Verification** | Verification milestones (baseline, monitoring, audit) trigger automatic smart-contract payouts — no delays, no manual settlement | Solidity / Chainlink |
| 📖 **Decentralised Registry** | Public registry replacing closed-silo databases. Anyone can verify a credit's origin, vintage, and retirement status via QR code or project ID | IPFS / The Graph |
| 📡 **Live Market Price Feed** | Real-time carbon price feeds from global exchanges power dynamic pricing to help farmers time their credit listings | Chainlink Oracles |

### Phase 3 — Advanced Features (Vision)

- **Satellite & Remote Sensing Integration** — Verify land use and biomass changes via Sentinel-2 / Landsat imagery
- **IoT Soil Sensors** — Real-time soil organic carbon (SOC) measurement for Tier-2/Tier-3 accuracy
- **Community Aggregation** — Pool smallholder credits to meet minimum listing thresholds
- **AI-Powered Recommendations** — Machine learning for optimal practice suggestions based on soil type, climate zone, and market conditions
- **Government Portal API** — Direct integration with national carbon registries for automated verification submissions
- **Multi-language Support** — Localization for Hindi, Spanish, French, Portuguese, Swahili
- **Apple Watch Companion** — Quick-glance credit portfolio and market price widget

---

## 🚀 Getting Started

### Prerequisites
- **iPad** or **Mac** with [Swift Playgrounds 4.4+](https://apps.apple.com/app/swift-playgrounds/id908519492)
- Alternatively: **Xcode 15+** on macOS

### Installation

```bash
# Clone the repository
git clone https://github.com/your-username/carbone.swiftpm.git

# Open in Swift Playgrounds
open carbone.swiftpm
```

Or simply **double-click** the `carbone.swiftpm` folder to open directly in Swift Playgrounds.

### Running
1. Open the project in Swift Playgrounds or Xcode
2. Select an iPhone or iPad simulator (or connected device)
3. Press **Run** (▶️)
4. No setup, no API keys, no internet required — it just works.

---

## 📁 Project Structure

```
carbone.swiftpm/
├── Package.swift           # Swift 6.0 package manifest (iOS 16+, zero deps)
├── MyApp.swift             # @main entry point, CarboneStore injection
├── ContentView.swift       # App phase routing + MainTabView (4 tabs)
├── Models.swift            # All enums, data models, CarboneStore, CarboneCalculator
├── Theme.swift             # CarboneTheme (colors), CarboneFont, reusable modifiers
├── DashboardView.swift     # Portfolio dashboard, stats, charts, project management
├── CalculatorView.swift    # 4-step wizard, live preview, MapKit integration
├── ResultsView.swift       # Metric grids, bar chart, area chart, organic boost
├── LearnView.swift         # 8-topic knowledge base, search, fact carousel
├── MarketView.swift        # Market hub with 4 detail sub-views
├── MapPickerView.swift     # MKMapView polygon drawing, Shoelace area calc
├── OnboardingView.swift    # 3-step user onboarding (name → country → role)
├── SplashView.swift        # Cinematic animated splash screen
├── TutorialView.swift      # 4-step interactive tutorial carousel
├── SettingsView.swift      # Profile, preferences, about, future scope
├── LandingView.swift       # Alternative landing page (preserved)
└── README.md               # This file
```

---

## 📊 App Statistics

| Metric | Value |
|--------|-------|
| Total Swift Files | 15 |
| External Dependencies | 0 |
| Land Categories | 6 |
| Farming Practices | 5 |
| Credit Tiers | 5 |
| Area Units | 8 (including 3 South Asian) |
| Supported Countries | 5 |
| Learn Topics | 8 |
| Carbon Exchanges Profiled | 6 |
| Tutorial Steps | 4 |
| Onboarding Steps | 3 |
| Charts & Visualizations | 3 (bar, area, portfolio) |

---

## 📚 References

1. IPCC (2006). *2006 IPCC Guidelines for National Greenhouse Gas Inventories*. Volume 4: Agriculture, Forestry and Other Land Use. https://www.ipcc-nggip.iges.or.jp/public/2006gl/vol4.html
2. IPCC (2019). *2019 Refinement to the 2006 IPCC Guidelines for National Greenhouse Gas Inventories*. https://www.ipcc.ch/report/2019-refinement-to-the-2006-ipcc-guidelines-for-national-greenhouse-gas-inventories/
3. IPCC (2023). *AR6 Synthesis Report: Climate Change 2023*. https://www.ipcc.ch/report/sixth-assessment-report-cycle/
4. UNFCCC (2015). *Paris Agreement*. Article 6 — Market Mechanisms. https://unfccc.int/process-and-meetings/the-paris-agreement
5. Gold Standard. *Gold Standard for the Global Goals*. https://www.goldstandard.org
6. Verra. *Verified Carbon Standard (VCS)*. https://verra.org/programs/verified-carbon-standard/
7. American Carbon Registry. *ACR Standards and Methodologies*. https://americancarbonregistry.org
8. European Commission. *EU Emissions Trading System (EU ETS)*. https://climate.ec.europa.eu/eu-action/eu-emissions-trading-system-eu-ets_en
9. UK Government. *UK Emissions Trading Scheme*. https://www.gov.uk/government/publications/participating-in-the-uk-ets
10. Bureau of Energy Efficiency, India. *Carbon Credit Trading Scheme (CCTS)*. https://beeindia.gov.in
11. UN SDGs. *The 17 Goals*. https://sdgs.un.org/goals
12. UNFCCC. *REDD+ Reducing Emissions from Deforestation and Forest Degradation*. https://redd.unfccc.int

---

## 🏷️ License

This project is licensed under the **MIT License** — see [LICENSE](LICENSE) for details.

---

## 🙏 Acknowledgements

- **IPCC** — For providing the scientific foundation of Tier-1 emission factors
- **UNFCCC** — For the Paris Agreement framework and Article 6 market mechanisms
- **Gold Standard & Verra** — For setting the benchmark in voluntary carbon credit verification
- **Apple** — For Swift Playgrounds and the SwiftUI framework
- **Global farming communities** — The inspiration behind making carbon credit tools accessible, offline, and free

---

<p align="center">
  <b>🌿 CARBONE — Estimate · Visualize · Act 🌿</b><br/>
  <i>Built with ❤️ in Swift Playgrounds</i>
</p>
