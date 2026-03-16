import '../models/contact_model.dart';
import 'similarity_service.dart';

/// Service to handle contact search and ranking
class SearchService {
  /// Search contacts and return top results by similarity
  /// 
  /// Process:
  /// 1. Filter contacts by first letter of first name
  /// 2. Calculate similarity scores for first and last names
  /// 3. Rank by combined similarity score
  /// 4. Return top [limit] results
  static List<SearchResult> searchContacts({
    required List<ContactModel> contacts,
    required String searchQuery,
    int limit = 3,
  }) {
    if (searchQuery.trim().isEmpty) {
      return [];
    }

    // Parse search query
    final parts = searchQuery.trim().split(RegExp(r'\s+'));
    final searchFirstName = parts[0].toLowerCase();
    final searchLastName = parts.length > 1 ? parts.sublist(1).join(' ').toLowerCase() : '';

    if (searchFirstName.isEmpty) {
      return [];
    }

    // Step 1: Filter by first letter of first name
    final firstLetter = searchFirstName[0];
    final filtered = contacts
        .where((contact) => contact.firstName.toLowerCase().startsWith(firstLetter))
        .toList();

    // Step 2: Calculate similarity scores for all filtered contacts
    final results = filtered
        .map((contact) {
          // Calculate first name similarity
          final firstNameScore = SimilarityService.calculateSimilarity(
            searchFirstName,
            contact.firstName.toLowerCase(),
          );

          // Calculate last name similarity if provided
          double lastNameScore = 0.0;
          if (searchLastName.isNotEmpty && contact.lastName.isNotEmpty) {
            lastNameScore = SimilarityService.calculateSimilarity(
              searchLastName,
              contact.lastName.toLowerCase(),
            );
          }

          // Calculate total score
          // If last name query is provided, use weighted average of both
          // Otherwise, only first name score
          final totalScore = searchLastName.isNotEmpty && contact.lastName.isNotEmpty
              ? (firstNameScore * 0.7 + lastNameScore * 0.3)
              : firstNameScore;

          return SearchResult(
            contact: contact,
            totalScore: totalScore,
            firstNameScore: firstNameScore,
            lastNameScore: lastNameScore,
          );
        })
        .toList();

    // Step 3: Sort by total score (descending)
    results.sort((a, b) => b.totalScore.compareTo(a.totalScore));

    // Step 4: Return top results
    return results.take(limit).toList();
  }

  /// Get all contacts filtered by first letter and sorted by similarity
  static List<ContactModel> getFilteredContacts({
    required List<ContactModel> contacts,
    required String firstLetter,
  }) {
    if (firstLetter.isEmpty) {
      return contacts;
    }

    final normalized = firstLetter.toLowerCase();
    final filtered = contacts
        .where((contact) =>
            contact.firstName.toLowerCase().startsWith(normalized))
        .toList();

    return filtered;
  }
}
