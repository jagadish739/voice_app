/// Model class to represent a contact with first and last name
class ContactModel {
  final String id;
  final String firstName;
  final String lastName;
  final String displayName;
  final String? phoneNumber;

  ContactModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.displayName,
    this.phoneNumber,
  });

  /// Get full name (first + last)
  String get fullName {
    return '$firstName $lastName'.trim();
  }

  @override
  String toString() => 'ContactModel(id: $id, name: $displayName)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContactModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Model to represent search results with similarity score
class SearchResult {
  final ContactModel contact;
  final double totalScore;
  final double firstNameScore;
  final double lastNameScore;

  SearchResult({
    required this.contact,
    required this.totalScore,
    required this.firstNameScore,
    required this.lastNameScore,
  });

  @override
  String toString() => 'SearchResult(contact: ${contact.displayName}, score: $totalScore)';
}
