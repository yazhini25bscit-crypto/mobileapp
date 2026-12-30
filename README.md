# Savevia — Government Scheme Bookmark Guide

> **"Government Schemes Made Simple"** / **"அரசுத் திட்டங்கள் எளிமையாக"**

---

## Project Overview

| Attribute | Value |
|---|---|
| **App Name** | **Savevia** |
| **Project ID** | `com.savevia.app.savevia` (`version: 1.0.0+1`) |
| **Category** | Government Services — Scheme Bookmark |
| **Platform** | Android APK (with Flutter Web support) |
| **Supported Languages** | English & Tamil (`தமிழ்`) |
| **Source Directory** | [Source-Code/](Source-Code/) |
| **Repository** | `https://github.com/yazhini25bscit-crypto/mobileapp.git` |

---

## Project Description

**Savevia** is a bilingual (**English + Tamil**) Flutter mobile application designed to give citizens simple, structured, and reliable access to government welfare and service schemes. Instead of navigating scattered portals, users can search verified scheme details, inspect clear real-life citizen examples, check eligibility by age, income, occupation, and state, bookmark schemes into organized workflow stages, and complete interactive document and application checklists offline.

---

## Project Objectives

1. **Simplify Scheme Discovery**: Present central and state government schemes with plain-language summaries, benefits, eligibility rules, required documents, official `.gov.in` links, and verification dates.
2. **Organize Scheme Bookmarks**: Allow citizens to bookmark schemes, categorize their progress (`Shortlisted`, `Preparing Docs`, `Applied`), pin priority items, and record personal reminders.
3. **Improve Application Readiness**: Reduce incomplete submissions through an interactive **Universal Document Readiness Checklist** and per-scheme **Next-Step Action Plans**.
4. **Provide Bilingual Accessibility**: Deliver full **English** and **Tamil (`தமிழ்`)** support across navigation, search, scheme metadata, notifications, and FAQs.
5. **Preserve Offline-First Privacy**: Store user profiles, bookmarks, checklists, activity logs, and notification history locally on-device using SQLite and SharedPreferences.

---

## Application Features

- **Civic Blue, Green & White Material 3 UI**: High-contrast light and dark themes (`AppTheme.light` / `AppTheme.dark`), gradient hero cards, and custom blue-green-white Savevia bookmark launcher and Android adaptive icons.
- **Animated Splash & Bilingual Onboarding**: Animated `SplashScreen` followed by a 3-slide `OnboardingScreen` with instant **English / தமிழ்** language selection.
- **Authentication & Guest Access**: Full registration, login, forgot password reset, form validation, SHA-256 password hashing (`crypto`), and one-tap **Guest Login** (`AuthScreen`).
- **Home Dashboard (`GuideHomeScreen`)**: Quick search shortcut, unread notification badge, saved schemes preview strip, quick-access tools, 8 service categories, citizen example spotlights, and popular schemes.
- **8 Service Categories (`SchemeCategory`)**: Education, Agriculture, Healthcare, Women, Employment, Housing, Senior Citizen, and MSME & Credit.
- **Verified Official Government Catalog**: 12 curated schemes (including Post-Matric Scholarship, Pudhumai Penn, NAPS Apprenticeship, NMMS, Ayushman Bharat PM-JAY, PM Awas, PMMVY, Sukanya Samriddhi, PM-KISAN, PM MUDRA, PM Vishwakarma, and SCSS) with `.gov.in` URLs and verification dates.
- **Side-by-Side Scheme Comparison (`SchemeComparisonScreen`)**: Compare any two schemes across benefits, department, eligibility criteria, required documents, application process, and verification dates.
- **Bilingual Help & FAQ (`FaqScreen`)**: Searchable expandable Q&A items in both English and Tamil.
- **Profile & Settings (`ProfileSettingsScreen`)**: Profile editor (name, age, state, occupation), language selector, notification preferences shortcut, privacy policy dialog, and logout.

---

## Working Functionalities

1. **Bilingual Keyword & Multi-Filter Search (`SearchSchemesScreen` & `SchemeSearchService`)**
   - Supports instant relevance-ranked search across scheme titles, ministries/departments, benefits, eligibility rules, documents, tags, and citizen examples in both English and Tamil (preserving Unicode Tamil combining characters via `SearchUtils`).
   - Filters results by `SchemeCategory`, `ApplicationChannel` (`Online Portal`, `Local Civic Office`, `Online or Service Center`), and maintains recent search chips.

2. **Persistent Scheme Bookmarking & Organization (`BookmarksScreen` & `BookmarkProvider`)**
   - Users can bookmark/unbookmark schemes from any listing or detail page, search inside saved schemes, filter by status (`Shortlisted`, `Preparing Docs`, `Applied`) or category, pin priority schemes, add personal notes (`BookmarkNoteSheet`), and copy a plain-text readiness digest to the clipboard (`ExportService`).

3. **Age, Income, Occupation & State Eligibility Checker (`EligibilityMatcherScreen` & `EligibilityService`)**
   - Citizens adjust sliders and selectors for **Age**, **Annual Household Income**, **Occupation/Role**, **State**, **Residence Area**, and benefit preferences (`DBT` / `Health & Skill`) to generate ranked `EligibilityMatchResult` cards with explicit match explanations and one-tap bookmarking.

4. **Interactive Document & Next-Step Checklists (`ChecklistActivityScreen` & `ChecklistProvider`)**
   - Tracks a 6-item **Universal Document Readiness** checklist (Aadhaar mobile link, NPCI/DBT bank seeding, income certificate, ration/residence proof, digital PDFs, application receipt) alongside per-scheme numbered action timelines (`NextStepTimeline`) with automatic persistence.

5. **Scheme Detail Guide with Official Portal Links (`SchemeDetailScreen`)**
   - Organizes every scheme into four tabs (**Overview**, **Eligibility & Docs**, **Examples**, **Apply Steps**), displays the verification date (`verifiedDate`), logs view events, and launches verified `.gov.in` portals via `url_launcher` (with clipboard fallback).

6. **Activity Tracker & Recently Viewed History (`ActivityTrackerScreen` & `ActivityProvider`)**
   - Tracks bookmarked count, ready documents, completed checklist steps, recently viewed schemes, and a chronological SQLite activity timeline (`viewed`, `bookmarked`, `checklist`, `eligibility`, `compared`).

7. **Local Notifications & Alert Preferences (`NotificationsScreen` & `NotificationProvider`)**
   - Integrates `flutter_local_notifications` for Android alerts and stores notification history in SQLite across four configurable categories (`Scheme Reminders`, `Scheme Updates`, `Pending Documents`, `Deadline Alerts`), including a live test reminder trigger.

---

## Target End Users

- **Students & Youth**: Discovering scholarships, merit grants, and paid industrial apprenticeships.
- **Farmers & Rural Workers**: Tracking income support installments, e-KYC, and land-seeding steps.
- **Women & Caregivers**: Planning maternity benefits, girl-child savings, and higher-education support.
- **Artisans & Small Business Owners**: Accessing collateral-free microcredit and traditional craft toolkit grants.
- **Families & Senior Citizens**: Managing cashless health coverage, housing subsidies, and quarterly pension deposits.

---

## Technologies Used

| Layer | Technology / Package | Purpose |
|---|---|---|
| **Framework & Language** | Flutter `3.50.3` / Dart `^3.14.3` | Cross-platform mobile & web UI |
| **UI System** | `material_ui: ^1.1.0`, `cupertino_icons: ^1.0.8` | Material 3 widgets, themes, and civic iconography |
| **Local Database** | `sqflite: ^2.4.8`, `path: ^1.9.1` | On-device SQLite relational storage |
| **Key-Value Storage** | `shared_preferences: ^2.5.6` | Persistent bookmarks, checklists, language & session prefs |
| **Local Notifications** | `flutter_local_notifications: ^23.2.0` | Android reminder & deadline notifications |
| **External Links** | `url_launcher: ^6.3.3` | Opening official `.gov.in` scheme portals |
| **Security Hashing** | `crypto: ^3.0.6` | SHA-256 password hashing for local accounts |
| **Android Build Config** | `compileSdk = 37`, Java 17, Gradle Kotlin DSL | Android APK compilation & core library desugaring |
| **Testing & Linting** | `flutter_test`, `flutter_lints: ^6.0.0` | Static analysis, unit tests, and widget integration tests |

---

## Technical Flow

1. **App Startup & Routing (`main.dart` → `SaveviaApp`)**:
   - Initializes `StorageService`, `DatabaseService`, `LanguageProvider`, `AuthProvider`, `BookmarkProvider`, `ChecklistProvider`, `SearchFilterProvider`, `ActivityProvider`, and `NotificationProvider`.
   - Seeds the verified scheme catalog into the `schemes` table and restores user session and language preferences.
2. **Entry Pipeline**:
   - `SplashScreen` animates the Savevia emblem and tagline → transitions to `OnboardingScreen` (until completed) → transitions to `AuthScreen` (login, register, forgot password, or guest login) → unlocks the 5-tab `Scaffold` + `NavigationBar` (`Home`, `Search`, `Saved`, `Checklist`, `More`).
3. **Citizen Interaction Loop**:
   - Selecting a category or searching updates `SearchFilterProvider` → opening a scheme pushes `SchemeDetailScreen` and logs a `viewed` record in `ActivityProvider` → bookmarking or toggling checklist steps updates `BookmarkProvider` / `ChecklistProvider` and persists to `SharedPreferences` + SQLite → exporting generates a formatted readiness checklist via `ExportService`.

---

## Application Architecture

### Layered Structure (`Source-Code/lib/`)

```text
Source-Code/lib/
├── main.dart                         # App entry point
├── app.dart                          # Root SaveviaApp & NavigationBar orchestration
├── core/
│   ├── constants/                    # BookmarkStatus, SchemeCategory enums
│   ├── l10n/                         # AppStrings & AppLanguage (English + Tamil)
│   ├── theme/                        # AppColors, AppTypography, AppSpacing, AppTheme
│   └── utils/                        # Formatters & Unicode SearchUtils
├── data/                             # Curated schemes, universal checklist & FAQ datasets
├── models/                           # Scheme, SchemeExample, EligibilityRule, ChecklistStep,
│                                     # BookmarkEntry, CitizenProfile, UserAccount,
│                                     # AppNotificationItem, ActivityLogEntry
├── providers/                        # ChangeNotifier state managers (Auth, Language,
│                                     # Bookmark, Checklist, SearchFilter, Activity, Notification)
├── services/                         # DatabaseService (SQLite), StorageService,
│                                     # SchemeSearchService, EligibilityService, ExportService
├── screens/                          # Splash, Onboarding, Auth, Home, Search, Bookmarks,
│                                     # Checklist, Detail, Eligibility, Compare, Activity,
│                                     # Notifications, FAQ, Profile & Settings
└── widgets/                          # Reusable civic cards, timelines, chips, banners & sheets
```

### SQLite Database Schema (`savevia_v1.db`)

| Table | Stored Data |
|---|---|
| `users` | Registered citizen accounts (`id`, `full_name`, `email`, `password_hash`, `state`, `occupation`, `age`, `is_guest`, `created_at`) |
| `schemes` | Seeded official scheme metadata (`id`, `title`, `category`, `ministry`, `official_url`, `verified_date`) |
| `bookmarks` | Saved scheme bookmark schema (`scheme_id`, `status`, `personal_note`, `is_pinned`, `saved_at`) |
| `checklist_progress` | Document and step completion records (`item_id`, `scheme_id`, `completed`, `updated_at`) |
| `preferences` | Key-value settings (`pref_key`, `pref_value`) |
| `activity_history` | Citizen action timeline (`id`, `action_type`, `scheme_id`, `title`, `created_at`) |
| `notifications` | Bilingual notification history (`id`, `title`, `title_ta`, `body`, `body_ta`, `type`, `scheme_id`, `created_at`, `is_read`) |

*(For headless widget/unit testing and Web environments where native SQLite bindings are unavailable, `DatabaseService` switches cleanly to an in-memory store with identical method contracts.)*

---

## Repository Structure

| Path | Purpose |
|---|---|
| [README.md](README.md) | Root project documentation |
| [Source-Code/](Source-Code/) | Complete Flutter + Dart source code, tests, Android & Web configs |
| [Source-Code/Readme.md](Source-Code/Readme.md) | Module summary inside the Flutter source folder |
| [apk/](apk/) | Local release APK output folder (`Savevia-1.0.0.apk`, `Savevia-1.0.0-arm64-v8a.apk`) |
| [assets/](assets/) | Screenshots and documentation assets |
| [setup/](setup/) | Template workflow configuration and utilities |

---

## Installation Instructions and Execution Steps

### Prerequisites

- **Flutter SDK** `3.50.x` (Dart `^3.14.3`)
- **Java JDK 17** and **Android SDK** (API 37 configured via `compileSdk = 37`)
- **Git** and an Android device/emulator (optional, for APK installation)

### Step-by-Step Execution

1. **Clone the repository**
   ```powershell
   git clone https://github.com/yazhini25bscit-crypto/mobileapp.git
   cd mobileapp/Source-Code
   ```

2. **Install Flutter dependencies**
   ```powershell
   flutter pub get
   ```

3. **Run static analysis and automated tests**
   ```powershell
   flutter analyze
   flutter test
   ```
   Verified result: `No issues found!` and all **17** unit & widget tests pass across `test/models_test.dart`, `test/providers_test.dart`, `test/services_test.dart`, and `test/widget_test.dart`.

4. **Run the app on an emulator or connected Android device**
   ```powershell
   flutter run
   ```

5. **Build the release Android APK**
   ```powershell
   flutter build apk --release
   Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\Savevia-1.0.0.apk -Force
   ```

6. **Install the release APK on a connected Android phone**
   ```powershell
   adb install -r ..\apk\Savevia-1.0.0.apk
   ```
