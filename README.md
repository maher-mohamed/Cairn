<div align="center">

  <h1>⛰️ Cairn</h1>
  <p><strong>The AI-Powered Collaborative Talent Ecosystem & Smart Team Formation Platform</strong></p>

  <p>
    <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"></a>
    <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart"></a>
    <a href="https://material.io"><img src="https://img.shields.io/badge/UI-Material_3-7B1FA2?style=for-the-badge&logo=materialdesign&logoColor=white" alt="Material 3"></a>
    <a href="#"><img src="https://img.shields.io/badge/Platform-Android_%7C_iOS-00E676?style=for-the-badge&logo=android&logoColor=black" alt="Platform"></a>
    <a href="#license"><img src="https://img.shields.io/badge/License-All_Rights_Reserved-red.svg?style=for-the-badge" alt="License: All Rights Reserved"></a>
  </p>

  <p><i>Connecting developers, designers, data scientists, and mentors to build real-world products together.</i></p>

  ---
</div>

## 📌 Executive Summary & Vision

**Cairn** is an AI-driven startup platform designed to solve the talent isolation problem in tech. Finding compatible teammates with complementary skills, matched experience levels, and aligned availability is often frustrating and inefficient.

Cairn bridges this gap by acting as an intelligent matchmaker, learning copilot, and project execution workspace. It matches builders into balanced cross-functional teams, provides real-world industry briefs, connects teams with expert mentors, and offers direct access to company-sponsored project bounties.

---

## ✨ Core Features & Platform Modules

### 🤖 1. AI Team Matchmaking & Recommendation
- **Skill Gap Coverage:** Analyzes candidate profile skills against open team roles (e.g. Backend, Frontend, Data & AI, Mobile, UI/UX, DevOps).
- **Match Score Engine:** Calculates compatibility percentages based on skill overlap, track fit, experience level, and weekly available hours.
- **AI Match Reasons:** Explains *why* a candidate fits a team (e.g. *"Your REST API and Python experience complements their mobile client team"*).

### ⚡ 2. Collaborative Workspace & AI Copilot
- **Milestone & Task Tracking:** Real-time project board tracking sprints from repo creation to deployment.
- **Embedded Cairn AI Chat:** AI assistant integrated into team chat to detect blockers, summarize task statuses, and suggest code/architecture fixes.
- **Join Request Management:** Team leads receive AI-filtered application cards complete with applicant fit breakdown and instant approval/rejection workflows.

### 🎯 3. Skill Matrix & Interactive Learning Radar
- **Skill Assessment & Verification:** Interactive skill slider and level categorizations (Beginner, Intermediate, Advanced).
- **Tracks & Specializations:** Support for 6 core technical tracks: Backend, Frontend, Mobile, Data & AI, DevOps, and UI Design.
- **Cairn Academy & Briefs:** Real-world project briefs (e.g. Inventory Pulse, Retail Dashboard) with full functional specifications and requirements.

### 👨‍🏫 4. Mentorship Marketplace & Booking
- **Vetted Industry Experts:** Direct access to Senior Architects and Product Designers for 1-on-1 mentorship.
- **Instant Booking Flow:** Slot selection, topic selection, and seamless booking confirmations.

### 🏢 5. Company Bounties & Competitions
- **Real-world Sponsored Projects:** Access to corporate project listings with transparent budgets (EGP/USD), skill requirements, and direct application pathways.

---

## 🎨 UI/UX & Design System

Cairn features a custom-crafted **Obsidian Dark Aesthetic** built for focus and clarity.

- **Color Palette:**
  - `Background`: Deep Obsidian (`#0F1115`)
  - `Surface / Card`: Dark Charcoal Slate (`#181A20` / `#222630`)
  - `Primary Accent`: Emerald Glow (`#10B981`) & Royal Amethyst (`#8B5CF6`)
  - `Text`: High-contrast pure white (`#FFFFFF`) & Muted slate (`#9CA3AF`)
- **Typography:** Modern clean sans-serif scale (`CairnTypography`) with Google Fonts integration.
- **Components:** Modular atomic widgets (`CairnCard`, `CairnButton`, `CairnInputField`, `CairnTopBar`, `CairnBottomNav`).

---

## 🏗️ Architecture & Project Structure

The project follows a scalable, maintainable Flutter architecture:

```
cairn/
├── lib/
│   ├── main.dart                  # Application entry point & theme initialization
│   ├── data/
│   │   └── cairn_demo_data.dart    # Domain data models & mock dataset
│   ├── domain/                    # Pure logic: matching, recommendations, review scoring
│   ├── models/                    # Plain data classes used by state and screens
│   ├── navigation/
│   │   └── cairn_routes.dart      # Centralized route definitions
│   ├── screens/                   # 30+ Production UI screens
│   │   ├── onboarding_screen.dart # Interactive onboarding & value proposition
│   │   ├── home_screen.dart       # Main dashboard & AI team recommendations
│   │   ├── workspace_screen.dart  # Team milestone & task management
│   │   ├── chat_screen.dart       # Team chat with Cairn AI copilot
│   │   ├── brief_screen.dart      # Real-world project specification screen
│   │   ├── mentors_screen.dart    # Mentorship marketplace
│   │   ├── booking_screen.dart    # Mentor appointment booking
│   │   ├── profile_screen.dart    # Builder profile & skill matrix
│   │   ├── skills_screen.dart     # Interactive skill setup & level tuning
│   │   ├── teams_screen.dart      # Full team exploration & search
│   │   ├── team_detail_screen.dart# Deep-dive team profile & join request
│   │   └── ...                    # Academy, Settings, Notifications, Companies, etc.
│   ├── state/
│   │   ├── cairn_app_state.dart   # Reactive state management with InheritedNotifier
│   │   └── slices/                # Profile, notifications and settings state
│   ├── theme/
│   │   ├── cairn_colors.dart     # Color constants & token mapping
│   │   ├── cairn_theme.dart      # ThemeData configuration
│   │   ├── cairn_typography.dart # Font styles & typographic scale
│   │   └── cairn_spacing.dart    # Margin & padding design tokens
│   └── widgets/                   # Reusable UI component library
│       ├── cairn_app_bar.dart     # Custom top navigation bar
│       ├── cairn_bottom_nav.dart   # Bottom navigation bar
│       ├── cairn_buttons.dart     # Primary, secondary, outline & icon buttons
│       ├── cairn_cards.dart       # Team, Mentor, Project & Metric cards
│       ├── cairn_inputs.dart      # Custom text inputs, search & dropdowns
│       └── cairn_logo.dart        # Cairn brand logo widget
├── test/                          # Unit and widget tests
├── android/                       # Android native configuration
├── ios/                           # iOS native configuration
└── pubspec.yaml                   # Flutter project configuration & dependencies
```

---

## 🚦 Getting Started

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (`>= 3.14.0`)
- [Dart SDK](https://dart.dev) (`>= 3.0.0`)
- Android Studio / VS Code with Flutter extensions.

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/maher-mohamed/Cairn.git
   cd Cairn
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the application:**
   ```bash
   flutter run
   ```

### Running Tests
Execute the unit and widget test suite:
```bash
flutter test
```

---

## 🗺️ Product Roadmap

- [x] **Phase 1 — MVP Core (Completed)**
  - UI Design System & Component Library.
  - AI Team Matchmaking & Compatibility Scoring Engine.
  - Interactive Skill Matrix & Onboarding Carousel.
  - Workspace Task Board, Milestones & Team Chat with AI Copilot.
  - Mentorship Booking & Company Bounties UI.

- [ ] **Phase 2 — Live Backend Integration (In Progress)**
  - Authentication (Firebase Auth / Supabase Auth).
  - PostgreSQL / Firestore Realtime Database for live team chat and updates.
  - Push Notifications via FCM.

- [ ] **Phase 3 — Advanced AI Engine (Planned)**
  - Vector embeddings (LLM / LiteRT) for automated resume parsing and semantic skill matching.
  - Automated AI Project Brief Generation tailored to team skill levels.

- [ ] **Phase 4 — Monetization & Corporate Escrow (Planned)**
  - Secure escrow payments for company bounties.
  - Verified Credential Certificates for completed team projects.

---

## 🤝 Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for branch rules, commit style and checks. For how the code is organized, read [ARCHITECTURE.md](ARCHITECTURE.md).

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

Copyright (c) 2026 Maher Mohamed. All rights reserved. This is proprietary software. See `LICENSE` for the full notice.

---

<div align="center">
  <p>Built with ❤️ for builders, solopreneurs, and tech creators worldwide.</p>
  <p><strong>Cairn © 2026 — All Rights Reserved.</strong></p>
</div>
