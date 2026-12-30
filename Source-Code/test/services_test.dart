import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/core/constants/bookmark_status.dart';
import 'package:savevia/core/constants/scheme_categories.dart';
import 'package:savevia/data/scheme_repository.dart';
import 'package:savevia/models/bookmark_entry.dart';
import 'package:savevia/models/citizen_profile.dart';
import 'package:savevia/models/scheme.dart';
import 'package:savevia/services/eligibility_service.dart';
import 'package:savevia/services/export_service.dart';
import 'package:savevia/services/scheme_search_service.dart';

void main() {
  group('SchemeSearchService', () {
    test('returns matching schemes by keyword and ranks title matches first', () {
      final results = SchemeSearchService.search(
        SchemeRepository.allSchemes,
        const SchemeFilterCriteria(query: 'scholarship'),
      );

      expect(results, isNotEmpty);
      expect(results.first.category, SchemeCategory.education);
    });

    test('filters by category and application channel', () {
      final results = SchemeSearchService.search(
        SchemeRepository.allSchemes,
        const SchemeFilterCriteria(
          category: SchemeCategory.womenChild,
          channel: ApplicationChannel.offline,
        ),
      );

      expect(results.length, 1);
      expect(results.first.id, 'ssy-girl-child-savings');
    });
  });

  group('EligibilityService', () {
    test('matches student profile with education and skill schemes', () {
      const profile = CitizenProfile(
        role: CitizenRole.student,
        incomeTier: IncomeTier.ews,
        residenceArea: ResidenceArea.rural,
        needsFinancialSupport: true,
        needsSkillOrHealth: true,
      );

      final matches = EligibilityService.matchSchemes(
        SchemeRepository.allSchemes,
        profile,
      );

      final categories = matches.map((m) => m.scheme.category).toSet();
      expect(categories, contains(SchemeCategory.education));
      expect(categories, contains(SchemeCategory.employment));
      expect(matches.first.matchReasons, isNotEmpty);

      final scholarshipFirst = EligibilityService.matchSchemes(
        SchemeRepository.allSchemes,
        const CitizenProfile(
          role: CitizenRole.student,
          incomeTier: IncomeTier.ews,
          residenceArea: ResidenceArea.rural,
          needsFinancialSupport: true,
          needsSkillOrHealth: false,
        ),
      );
      expect(scholarshipFirst.first.scheme.category, SchemeCategory.education);
    });

    test('matches senior citizen profile with SCSS and Ayushman health cover', () {
      const profile = CitizenProfile(
        role: CitizenRole.seniorCitizen,
        incomeTier: IncomeTier.general,
        residenceArea: ResidenceArea.urban,
        needsSkillOrHealth: true,
      );

      final matches = EligibilityService.matchSchemes(
        SchemeRepository.allSchemes,
        profile,
      );
      final ids = matches.map((m) => m.scheme.id).toSet();
      expect(ids, contains('scss-senior-pension'));
      expect(ids, contains('pmjay-ayushman-health'));
    });
  });

  group('ExportService', () {
    test('formats scheme readiness summary with checklist state', () {
      final scheme = SchemeRepository.findById('nsp-post-matric')!;
      final entry = BookmarkEntry(
        schemeId: scheme.id,
        status: BookmarkStatus.preparing,
        savedAt: DateTime(2026, 9, 10),
        personalNote: 'Visit college clerk',
      );

      final summary = ExportService.formatSchemeReadinessSummary(
        scheme: scheme,
        bookmark: entry,
        completedStepIds: {scheme.nextSteps.first.id},
      );

      expect(summary, contains(scheme.title));
      expect(summary, contains('Preparing Docs'));
      expect(summary, contains('Visit college clerk'));
      expect(summary, contains('[x] 1.'));
    });
  });
}
