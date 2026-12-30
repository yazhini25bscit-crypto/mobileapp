/// Helpers for normalizing and tokenizing citizen search queries.
abstract final class SearchUtils {
  static String normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static List<String> tokenize(String query) {
    final cleaned = normalize(query);
    if (cleaned.isEmpty) return const [];
    return cleaned.split(' ').where((t) => t.isNotEmpty).toList();
  }

  static bool containsAllTokens(String haystack, List<String> tokens) {
    if (tokens.isEmpty) return true;
    final normalizedHaystack = normalize(haystack);
    return tokens.every(normalizedHaystack.contains);
  }
}
