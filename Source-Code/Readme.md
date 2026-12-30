# Savevia — Government Scheme Bookmark Guide

**Savevia** is a bilingual (**Tamil + English**) Flutter mobile application built to simplify citizen access to verified government welfare schemes, eligibility rules, clear real-life examples, searchable catalogs, interactive document checklists, and official portal next steps.

## Project Details

| Item | Details |
|---|---|
| **App Name** | Savevia |
| **Category** | Government Services — Scheme Bookmark |
| **Technology** | Flutter 3.50 + Dart 3.14 |
| **Platform** | Android APK (`apk/Savevia-1.0.0.apk`) |
| **Languages** | English & Tamil (`தமிழ்`) |
| **Database** | SQLite (`sqflite`) + Local Preferences (`shared_preferences`) |

## Objectives

1. Give citizens a focused, uncluttered digital guide for government schemes in plain English and Tamil.
2. Help users organize **scheme bookmarks** with status tags (`Shortlisted`, `Preparing Docs`, `Applied`), pins, and personal notes.
3. Reduce application rejections through interactive **document readiness checklists**, **age/income/occupation/state eligibility checks**, and clear real-world citizen examples.
4. Provide verified official `.gov.in` links, verification dates, local reminders, and side-by-side scheme comparison.

## Target End Users

- **Students & Youth** looking for scholarships and paid apprenticeships (Post-Matric, Pudhumai Penn, NMMS, NAPS).
- **Farmers & Rural Citizens** tracking income support and land-seeding steps (PM-KISAN).
- **Women & Caregivers** planning maternity support and girl-child savings (PMMVY, Sukanya Samriddhi).
- **Artisans & Micro-Entrepreneurs** exploring collateral-free loans and toolkits (PM MUDRA, PM Vishwakarma).
- **Families & Senior Citizens** seeking cashless health insurance, housing subsidies, and quarterly pension security (Ayushman Bharat, PM Awas, SCSS).

## Key Features

### Phase 1 — Foundation, Branding & Onboarding
- Blue, green, and white Material 3 civic design with smooth animations and dark-mode support.
- Custom blue-green-white **Savevia** bookmark & government pillar launcher and adaptive Android icons (`mipmap-*` + `mipmap-anydpi-v26`).
- Animated **Splash Screen** (`"Government Schemes Made Simple"` / `"அரசுத் திட்டங்கள் எளிமையாக"`).
- **3-Screen Onboarding** with integrated Tamil / English language selection.
- **Authentication**: Register, Login, Forgot Password reset, form validation, and Guest Login.

### Phase 2 — Discovery, Search & Scheme Details
- **Home Dashboard**: Search bar shortcut, unread notifications badge, Saved Schemes quick strip, Quick Tools, Service Categories, Citizen Examples, and Popular Schemes.
- **Bilingual Search**: Instant search by scheme name, department/ministry, category, and keywords in both English and Tamil.
- **Categories**: Education, Agriculture, Healthcare, Women, Employment, Housing, Senior Citizen, and MSME & Credit.
- **Scheme Details**: Verified benefits, eligibility rules, required documents, clear citizen examples, step-by-step application instructions, official `.gov.in` links (`url_launcher`), and verification dates.

### Phase 3 — Bookmarks, Eligibility & Checklists
- **Scheme Bookmarks & Saved Page**: Persistent bookmarking, in-saved search, status/category filters, pin toggle, personal notes, and clipboard summary export.
- **Eligibility Checker**: Evaluates **Age**, **Annual Income**, **Occupation**, **State**, and residence area with transparent match reasons.
- **Interactive Checklists**: Universal document readiness checklist + per-scheme action steps with automatic progress saving.

### Phase 4 — Advanced Citizen Tools
- **Activity Tracker**: Tracks bookmarked count, completed checklists, recently viewed schemes, and chronological activity history.
- **Notifications**: Local notifications (`flutter_local_notifications`) for reminders, scheme updates, pending documents, and deadlines, with notification settings and history.
- **Complete Tamil & English Localization**: Instant switching across navigation, headings, categories, scheme metadata, notifications, and FAQs.
- **Scheme Comparison**: Side-by-side comparison of benefits, department, eligibility, required documents, application process, and verification dates.
- **Help & FAQ**: Searchable bilingual Q&A guide.

### Phase 5 — Database, Profile & Release Build
- **SQLite Database (`DatabaseService`)**: Stores `users`, `schemes`, `bookmarks`, `checklist_progress`, `preferences`, `activity_history`, and `notifications`.
- **Profile & Settings**: Profile editing (name, age, state, occupation), language selector, notification settings, privacy policy dialog, and logout.

## Architecture & Workflow

```text
SplashScreen ─▶ OnboardingScreen (EN/தமிழ்) ─▶ AuthScreen (Login / Register / Guest)
                                                        │
                                                        ▼
                      SaveviaApp (5-Tab Material 3 NavigationBar)
       ┌──────────────┬──────────────┬──────────────┬──────────────┐
     Home           Search         Saved        Checklist        More
  (Dashboard)   (EN/TA Filter)  (Bookmarks)   (Action Plans) (Profile/Tools)
       │              │              │              │              │
       └──────────────┴──────┬───────┴──────────────┴──────────────┘
                             ▼
     SchemeDetailScreen • EligibilityMatcher • Compare • Activity • Notifications • FAQ
```

## Technologies Used

- **Flutter & Dart** (`material_ui`)
- **sqflite** & **path** — Local SQLite persistence
- **shared_preferences** — Fast preference & checklist persistence
- **flutter_local_notifications** — Android local alerts & reminders
- **url_launcher** — Opening verified official `.gov.in` portals
- **crypto** — SHA-256 password hashing

## Installation & Verification

```powershell
# 1. Install dependencies
cd Source-Code
flutter pub get

# 2. Run static analysis and tests
flutter analyze
flutter test

# 3. Build release Android APK
flutter build apk --release
```

To install the prebuilt release APK on a connected Android device:

```powershell
adb install -r ..\apk\Savevia-1.0.0.apk
```
