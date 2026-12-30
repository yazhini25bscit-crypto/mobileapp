import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/core/constants/bookmark_status.dart';
import 'package:savevia/core/utils/formatters.dart';
import 'package:savevia/core/utils/search_utils.dart';
import 'package:savevia/data/scheme_repository.dart';
import 'package:savevia/models/bookmark_entry.dart';
import 'package:savevia/models/checklist_item.dart';
import 'package:savevia/models/eligibility_rule.dart';
import 'package:savevia/models/scheme_example.dart';

void main() {
  group('Domain models & utilities', () {
    test('BookmarkEntry serializes and deserializes round-trip', () {
      final original = BookmarkEntry(
        schemeId: 'nsp-post-matric',
        status: BookmarkStatus.preparing,
        savedAt: DateTime(2026, 8, 14),
        personalNote: 'Need bonafide signature from office',
        isPinned: true,
      );

      final restored = BookmarkEntry.fromJson(original.toJson());
      expect(restored.schemeId, original.schemeId);
      expect(restored.status, BookmarkStatus.preparing);
      expect(restored.personalNote, original.personalNote);
      expect(restored.isPinned, isTrue);
      expect(restored.savedAt, DateTime(2026, 8, 14));
    });

    test('ChecklistStep and SchemeExample serialize cleanly', () {
      const step = ChecklistStep(
        id: 's-1',
        stepNumber: 1,
        title: 'Complete OTR',
        description: 'Generate ID via Aadhaar OTP',
        estimatedTime: '10 mins',
        tip: 'Keep mobile handy',
      );
      final restoredStep = ChecklistStep.fromJson(step.toJson());
      expect(restoredStep.id, 's-1');
      expect(restoredStep.tip, 'Keep mobile handy');

      const example = SchemeExample(
        id: 'ex-1',
        personaTitle: 'Ananya, B.Sc. Student',
        locationType: 'Semi-Urban',
        scenario: 'Needs semester tuition aid',
        benefitReceived: '₹14,500 tuition',
        outcome: 'Credited via DBT',
      );
      final restoredExample = SchemeExample.fromJson(example.toJson());
      expect(restoredExample.personaTitle, example.personaTitle);
      expect(restoredExample.outcome, example.outcome);

      const rule = EligibilityRule(
        label: 'Income',
        requirement: 'Under ₹2.5L',
      );
      expect(EligibilityRule.fromJson(rule.toJson()).isMandatory, isTrue);
    });

    test('SchemeRepository exposes complete catalog with examples and next steps', () {
      expect(SchemeRepository.allSchemes.length, greaterThanOrEqualTo(10));
      for (final scheme in SchemeRepository.allSchemes) {
        expect(scheme.eligibilityRules, isNotEmpty);
        expect(scheme.requiredDocuments, isNotEmpty);
        expect(scheme.examples, isNotEmpty);
        expect(scheme.nextSteps, isNotEmpty);
      }
      expect(SchemeRepository.findById('pm-kisan-income'), isNotNull);
      expect(SchemeRepository.findById('missing-id'), isNull);
    });

    test('Formatters and SearchUtils handle edge cases', () {
      expect(Formatters.completionPercentage(0, 0), '0%');
      expect(Formatters.completionPercentage(2, 4), '50%');
      expect(Formatters.pluralize(1, 'scheme'), '1 scheme');
      expect(Formatters.pluralize(3, 'scheme'), '3 schemes');

      expect(SearchUtils.tokenize('PM-KISAN  farmer!'), ['pm', 'kisan', 'farmer']);
      expect(
        SearchUtils.containsAllTokens('PM Kisan Farmer Support', ['kisan', 'support']),
        isTrue,
      );
    });
  });
}
