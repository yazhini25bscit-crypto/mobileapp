import '../core/constants/scheme_categories.dart';
import '../core/utils/search_utils.dart';
import '../models/scheme.dart';

/// Criteria used to search and filter government schemes.
class SchemeFilterCriteria {
  const SchemeFilterCriteria({
    this.query = '',
    this.category,
    this.channel,
    this.targetGroup,
    this.featuredOnly = false,
  });

  final String query;
  final SchemeCategory? category;
  final ApplicationChannel? channel;
  final String? targetGroup;
  final bool featuredOnly;

  bool get hasActiveFilters =>
      query.trim().isNotEmpty ||
      category != null ||
      channel != null ||
      (targetGroup != null && targetGroup!.isNotEmpty) ||
      featuredOnly;

  SchemeFilterCriteria copyWith({
    String? query,
    SchemeCategory? Function()? category,
    ApplicationChannel? Function()? channel,
    String? Function()? targetGroup,
    bool? featuredOnly,
  }) {
    return SchemeFilterCriteria(
      query: query ?? this.query,
      category: category != null ? category() : this.category,
      channel: channel != null ? channel() : this.channel,
      targetGroup: targetGroup != null ? targetGroup() : this.targetGroup,
      featuredOnly: featuredOnly ?? this.featuredOnly,
    );
  }
}

/// Searches, filters, and ranks government schemes by query relevance.
abstract final class SchemeSearchService {
  static List<Scheme> search(
    List<Scheme> catalog,
    SchemeFilterCriteria criteria,
  ) {
    final tokens = SearchUtils.tokenize(criteria.query);

    final filtered = catalog.where((scheme) {
      if (criteria.category != null && scheme.category != criteria.category) {
        return false;
      }
      if (criteria.channel != null &&
          scheme.applicationChannel != criteria.channel) {
        return false;
      }
      if (criteria.targetGroup != null && criteria.targetGroup!.isNotEmpty) {
        final targetNorm = criteria.targetGroup!.toLowerCase();
        final matchesTarget = scheme.targetGroups
            .any((g) => g.toLowerCase().contains(targetNorm));
        if (!matchesTarget) return false;
      }
      if (criteria.featuredOnly && !scheme.isFeatured) {
        return false;
      }
      if (tokens.isNotEmpty) {
        return SearchUtils.containsAllTokens(scheme.searchableText, tokens);
      }
      return true;
    }).toList();

    if (tokens.isEmpty) {
      filtered.sort((a, b) {
        if (a.isFeatured != b.isFeatured) {
          return a.isFeatured ? -1 : 1;
        }
        return a.title.compareTo(b.title);
      });
      return filtered;
    }

    filtered.sort((a, b) {
      final scoreDiff = _relevanceScore(b, tokens) - _relevanceScore(a, tokens);
      if (scoreDiff != 0) return scoreDiff;
      return a.title.compareTo(b.title);
    });

    return filtered;
  }

  static int _relevanceScore(Scheme scheme, List<String> tokens) {
    var score = 0;
    final titleNorm = SearchUtils.normalize(scheme.title);
    final shortNorm = SearchUtils.normalize(scheme.shortName);
    final tagsNorm = scheme.tags.map(SearchUtils.normalize).toList();
    final summaryNorm = SearchUtils.normalize(scheme.summary);

    for (final token in tokens) {
      if (titleNorm.contains(token)) score += 10;
      if (shortNorm.contains(token)) score += 8;
      if (tagsNorm.any((t) => t.contains(token))) score += 6;
      if (summaryNorm.contains(token)) score += 3;
    }
    if (scheme.isFeatured) score += 2;
    return score;
  }
}
