import 'package:string_similarity/string_similarity.dart';

/// Service to compute string similarity using multiple algorithms
class SimilarityService {
  /// Calculate similarity score between two strings (0.0 to 1.0)
  /// Uses Jaro-Winkler distance for better results with names
  static double calculateSimilarity(String input, String target) {
    if (input.isEmpty || target.isEmpty) {
      return 0.0;
    }

    // Normalize strings for better comparison
    final normalizedInput = input.toLowerCase().trim();
    final normalizedTarget = target.toLowerCase().trim();

    // Exact match
    if (normalizedInput == normalizedTarget) {
      return 1.0;
    }

    // Use the string_similarity package which uses Jaro-Winkler
    final similarity = StringSimilarity.compareTwoStrings(
      normalizedInput,
      normalizedTarget,
    );

    return similarity;
  }

  /// Calculate average similarity score from multiple comparisons
  /// Useful for comparing with variations of names
  static double calculateAverageSimilarity(
    String input,
    List<String> targets,
  ) {
    if (targets.isEmpty) {
      return 0.0;
    }

    final scores = targets.map((target) => calculateSimilarity(input, target));
    final sum = scores.fold<double>(0.0, (a, b) => a + b);

    return sum / targets.length;
  }
}
