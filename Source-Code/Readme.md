# Savevia — Government Scheme Bookmark Guide

**Savevia** is a focused Flutter mobile application that helps citizens discover, bookmark, and organize government welfare schemes with clear real-world examples, structured eligibility requirements, searchable content, and an actionable next-step checklist.

## Key Features

- **Guide & Clear Examples (`GuideHomeScreen`)**: Browse 8 government service categories, inspect real-life citizen scenarios (`SchemeExample`), and launch the interactive eligibility activity.
- **Searchable Scheme Catalog (`SearchSchemesScreen`)**: Filter by keyword, category, and application channel (`Online Portal`, `Local Civic Office`, `Online or Service Center`), with recent search chips and relevance ranking.
- **Organized Scheme Bookmarks (`BookmarksScreen`)**: Save schemes locally via `SharedPreferences`, organize by status (`Shortlisted`, `Preparing Docs`, `Applied`), pin priority schemes, attach personal notes, and export a formatted plain-text readiness digest.
- **Actionable Checklist (`ChecklistActivityScreen`)**: Track universal citizen document readiness (Aadhaar mobile link, NPCI/DBT seeding, income certificate) alongside per-scheme step-by-step checklists.
- **Guided Eligibility Matcher (`EligibilityMatcherScreen`)**: Interactive profile matcher recommending relevant schemes with transparent match reasons.

## Architecture (`lib/`)

```text
lib/
├── core/
│   ├── constants/   # SchemeCategory & BookmarkStatus enums
│   ├── theme/       # Civic light/dark Material 3 theme tokens
│   └── utils/       # Formatting & search normalization helpers
├── data/            # Curated schemes & universal readiness checklist
├── models/          # Scheme, SchemeExample, EligibilityRule, BookmarkEntry, CitizenProfile
├── providers/       # BookmarkProvider, ChecklistProvider, SearchFilterProvider
├── screens/         # Guide, Search, Bookmarks, Checklist, SchemeDetail, EligibilityMatcher
├── services/        # StorageService, SchemeSearchService, EligibilityService, ExportService
├── widgets/         # Reusable civic cards, timelines, chips, and bottom sheets
├── app.dart
└── main.dart
```

## Verification

Run static analysis and the unit + widget test suite from `Source-Code/`:

```powershell
flutter pub get
flutter analyze
flutter test
```
