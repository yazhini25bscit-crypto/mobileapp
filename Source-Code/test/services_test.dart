import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/core/constants/bookmark_status.dart';
import 'package:savevia/core/constants/scheme_categories.dart';
import 'package:savevia/data/faq_data.dart';
import 'package:savevia/data/scheme_repository.dart';
import 'package:savevia/models/bookmark_entry.dart';
import 'package:savevia/models/citizen_profile.dart';
import 'package:savevia/models/scheme.dart';
import 'package:savevia/services/database_service.dart';
import 'package:savevia/services/eligibility_service.dart';
import 'package:savevia/services/export_service.dart';
import 'package:savevia/services/scheme_search_service.dart';

void main() {
  group('SchemeSearchService', () {
    test('returns matching schemes by keyword in English and Tamil', () {
      final results = SchemeSearchService.search(
        SchemeRepository.allSchemes,
        const SchemeFilterCriteria(query: 'scholarship'),
      );
      expect(results, isNotEmpty);
      expect(results.first.category, SchemeCategory.education);

      final tamilResults = SchemeSearchService.search(
        SchemeRepository.allSchemes,
        const SchemeFilterCriteria(query: 'விவசாயம்'),
      );
      expect(tamilResults, isNotEmpty);
      expect(tamilResults.first.id, 'pm-kisan-income');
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
    test('matches student profile with education and skill schemes including state', () {
      const profile = CitizenProfile(
        role: CitizenRole.student,
        incomeTier: IncomeTier.ews,
        residenceArea: ResidenceArea.rural,
        age: 19,
        annualIncomeLakhs: 1.8,
        state: 'Tamil Nadu',
        needsFinancialSupport: true,
        needsSkillOrHealth: true,
      );

      final matches = EligibilityService.matchSchemes(
        SchemeRepository.allSchemes,
        profile,
      );

      final ids = matches.map((m) => m.scheme.id).toSet();
      expect(ids, contains('tn-pudhumai-penn'));
      expect(ids, contains('nsp-post-matric'));
      expect(ids, contains('skill-apprenticeship-naps'));
    });

    test('matches senior citizen profile with SCSS and Ayushman health cover', () {
      const profile = CitizenProfile(
        role: CitizenRole.seniorCitizen,
        incomeTier: IncomeTier.general,
        residenceArea: ResidenceArea.urban,
        age: 65,
        state: 'Kerala',
        needsSkillOrHealth: true,
      );

      final matches = EligibilityService.matchSchemes(
        SchemeRepository.allSchemes,
        profile,
      );
      final ids = matches.map((m) => m.scheme.id).toSet();
      expect(ids, contains('scss-senior-pension'));
      expect(ids, contains('pmjay-ayushman-health'));
      expect(ids, isNot(contains('tn-pudhumai-penn')));
    });
  });

  group('DatabaseService, ExportService & FAQ', () {
    test('seeds schemes into database store and verifies verified dates/URLs', () async {
      final db = DatabaseService(useInMemory: true);
      await db.seedSchemes(SchemeRepository.allSchemes);
      expect(await db.countSeededSchemes(), SchemeRepository.allSchemes.length);

      for (final scheme in SchemeRepository.allSchemes) {
        expect(scheme.officialUrl, startsWith('https://'));
        expect(scheme.verifiedDate, isNotEmpty);
      }
      expect(saveviaFaqItems.length, greaterThanOrEqualTo(5));
    });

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
