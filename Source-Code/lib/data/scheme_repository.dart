import '../core/constants/scheme_categories.dart';
import '../models/scheme.dart';
import '../models/scheme_example.dart';
import 'education_schemes.dart';
import 'livelihood_schemes.dart';
import 'welfare_schemes.dart';

/// Central in-memory catalog of government schemes and curated citizen examples.
abstract final class SchemeRepository {
  static final List<Scheme> allSchemes = List<Scheme>.unmodifiable([
    ...educationSchemes,
    ...welfareSchemes,
    ...livelihoodSchemes,
  ]);

  static List<Scheme> get featuredSchemes =>
      allSchemes.where((s) => s.isFeatured).toList(growable: false);

  static Scheme? findById(String id) {
    for (final scheme in allSchemes) {
      if (scheme.id == id) return scheme;
    }
    return null;
  }

  static List<Scheme> byCategory(SchemeCategory category) {
    return allSchemes
        .where((s) => s.category == category)
        .toList(growable: false);
  }

  static int countByCategory(SchemeCategory category) {
    return allSchemes.where((s) => s.category == category).length;
  }

  /// Flattened pairs of (Scheme, SchemeExample) for spotlighting clear citizen stories.
  static List<({Scheme scheme, SchemeExample example})> get spotlightExamples {
    final results = <({Scheme scheme, SchemeExample example})>[];
    for (final scheme in allSchemes) {
      if (scheme.examples.isNotEmpty) {
        results.add((scheme: scheme, example: scheme.examples.first));
      }
    }
    return results;
  }
}
