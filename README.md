# Finia 💸 — Personal Finance Companion

> A production-ready Flutter personal finance app with local-first data persistence, analytics, and a No Spend Challenge system.

---

## Screenshots

| Onboarding | Home Dashboard | Transactions |
|---|---|---|
| Gradient 2-step setup | Balance card, charts, goals | Search, filter, swipe-delete |

| Goals / Challenge | Insights | Settings |
|---|---|---|
| Streak tracker + calendar | Category analytics | Profile, theme toggle |

---

## Features

### 🏠 Home Dashboard
- Greeting header with user name and date
- Gradient balance summary card (Income / Expenses / Balance)
- Spending donut chart by category (fl_chart)
- Last 7 days bar chart
- Monthly budget progress with over-budget warning
- Savings goals progress cards
- Recent 5 transactions with "See All"

### 💳 Transactions
- Grouped by date (Today / Yesterday / Date)
- Search by category or note
- Filter chips: All / Income / Expense / by Category
- Swipe-to-delete with **undo** snackbar
- Tap to edit existing transaction
- Add/Edit bottom sheet:
  - Amount input with numeric keyboard
  - Income / Expense toggle
  - Category grid picker (9 categories with icons)
  - Date picker
  - Optional note field
  - Full form validation

### 🎯 Goals & Challenges
- **No Spend Challenge**: Start a 7, 14, or 30-day challenge
  - Flame streak counter
  - Visual calendar (🟢 no-spend / 🔴 spent days)
  - Motivational messages by streak length
  - Achievement badges (3, 7, 14, 30 days)
  - Automatically marks spend days when expenses are added
- Savings Goals with target, current amount, and deadline
- Progress bars with percentage complete

### 📊 Insights
- Top spending category (highlighted card)
- Month-over-month expense bar chart
- Category breakdown with percentage and mini progress bar
- This week vs. last week comparison
- Biggest transaction this month
- Average daily spending

### ⚙️ Settings
- Edit name and monthly budget
- Currency selector (USD, EUR, GBP, INR, JPY, CAD, AUD)
- Light / Dark mode toggle (persisted)
- Clear all data with confirmation
- App version info

---

## Architecture

Feature-first folder structure:

```
lib/
├── core/
│   ├── theme/         # AppColors, AppTheme (light + dark)
│   ├── constants/     # AppConstants (box names, categories)
│   └── utils/         # Formatters, CategoryUtils
├── data/
│   ├── models/        # Hive-annotated models + pre-generated adapters
│   ├── repositories/  # CRUD + analytics queries
│   ├── providers/     # Repository Riverpod providers
│   └── local/         # SeedDataService (first-launch mock data)
├── features/
│   ├── onboarding/    # 2-step setup flow
│   ├── home/          # Dashboard with charts
│   ├── transactions/  # Full CRUD + bottom sheet
│   ├── goals/         # Challenge + savings goals
│   ├── insights/      # Analytics + charts
│   └── settings/      # Profile + preferences
├── shared/
│   ├── providers/     # app_providers.dart, router_provider.dart
│   └── widgets/       # Reusable widget library
└── main.dart
```

### State Management

**Riverpod** (`flutter_riverpod: ^2.5.1`) with `StateNotifierProvider`:

- `transactionsProvider` — reactive list, invalidated on any CRUD
- `userProfileProvider` — single profile, drives dark mode + currency
- `savingsGoalsProvider` — list of savings goals
- `noSpendChallengeProvider` — active challenge with streak logic
- `isDarkModeProvider` / `currencyProvider` — derived from profile

### Navigation

**GoRouter** with a `ShellRoute` for bottom navigation:
- `/onboarding` → redirect guard (skips if profile exists)
- `/home`, `/transactions`, `/goals`, `/insights` → shell tabs
- `/settings` → slide-in transition

### Data Persistence

**Hive** boxes:
| Box | Model | TypeId |
|-----|-------|--------|
| `transactions` | `TransactionModel` | 0 |
| `savings_goals` | `SavingsGoalModel` | 1 |
| `no_spend_challenges` | `NoSpendChallengeModel` | 2 |
| `user_profile` | `UserProfileModel` | 3 |

All Hive adapters are **pre-generated** (no build_runner step needed at runtime).

---

## Seed Data

On first launch after onboarding, the app seeds **17 realistic transactions** across two months and **2 savings goals** so that all charts and insights screens show meaningful data immediately.

---

## Design System

| Token | Value |
|-------|-------|
| Primary | `#4F46E5` (Deep Indigo) |
| Secondary | `#06B6D4` (Teal) |
| Income | `#2ECC71` |
| Expense | `#E74C3C` |
| Font – Body | DM Sans |
| Font – Headings | Sora |
| Card radius | 16px |
| Grid | 8px spacing |

Both **light and dark** themes are fully implemented and respect the user's toggle preference (stored in Hive).

---

## Packages Used

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter_riverpod` | ^2.5.1 | State management |
| `hive_flutter` | ^1.1.0 | Local persistence |
| `fl_chart` | ^0.69.0 | Charts (pie, bar) |
| `google_fonts` | ^6.2.1 | DM Sans + Sora typography |
| `intl` | ^0.19.0 | Date/number formatting |
| `uuid` | ^4.4.0 | ID generation |
| `go_router` | ^14.2.7 | Navigation + deep links |
| `flutter_slidable` | ^3.1.1 | Swipe-to-delete |
| `gap` | ^3.0.1 | Spacing utility |
| `lottie` | ^3.1.2 | Animation support |

---

## Setup & Running

### Prerequisites
- Flutter SDK ≥ 3.0.0
- Dart SDK ≥ 3.0.0

### Steps

```bash
# 1. Clone / navigate to the project
cd finia

# 2. Install dependencies
flutter pub get

# 3. Run the app (debug)
flutter run

# 4. Run on a specific device
flutter run -d <device_id>
```

> **Note**: No `build_runner` step is required. All Hive adapters are pre-generated and committed directly.

### Build Release APK

```bash
flutter build apk --release
```

---

## Assumptions

1. **Local-only data** — No backend or Firebase; all data is stored on-device via Hive.
2. **Single user** — The app is designed for one user profile per device.
3. **Pre-generated adapters** — Hive adapters are hand-written rather than requiring `build_runner`, ensuring zero additional setup steps.
4. **No Spend Challenge auto-tracking** — When an expense transaction is added during an active challenge period, that day is automatically marked as a "spend day" (streak reset on that day).
5. **Currency is display-only** — Exchange rates are not fetched; currency is a display preference only.
6. **Seed data** — Mock data is seeded only once after onboarding completion, not on every launch.

---

## License

MIT — Free to use, modify and distribute.
