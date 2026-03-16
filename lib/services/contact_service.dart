import 'package:flutter_contacts/flutter_contacts.dart';
import '../models/contact_model.dart';

/// Service to handle contact operations
class ContactService {
  /// Request permission to access contacts
  static Future<bool> requestContactPermission() async {
    try {
      final permission = await FlutterContacts.requestPermission();
      return permission;
    } catch (e) {
      return false;
    }
  }

  /// Get all contacts from the device
  static Future<List<ContactModel>> getAllContacts() async {
    try {
      final contacts = await FlutterContacts.getContacts(
        withProperties: true,
        withThumbnail: false,
      );

      return contacts
          .map((contact) => _convertToContactModel(contact))
          .where((contact) => contact.firstName.isNotEmpty)
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Convert Flutter Contact to ContactModel
  static ContactModel _convertToContactModel(Contact contact) {
    // ignore: dead_code, dead_null_aware_expression
    final firstName = contact.name.first ?? '';
    // ignore: dead_code, dead_null_aware_expression
    final lastName = contact.name.last ?? '';
    final phoneNumber = contact.phones.isNotEmpty ? contact.phones.first.number : null;

    return ContactModel(
      id: contact.id,
      firstName: firstName,
      lastName: lastName,
      displayName: contact.displayName,
      phoneNumber: phoneNumber,
    );
  }

  /// Filter contacts by first letter of first name
  static List<ContactModel> filterByFirstLetter(
    List<ContactModel> contacts,
    String firstLetter,
  ) {
    if (firstLetter.isEmpty) {
      return contacts;
    }

    final normalized = firstLetter.toLowerCase();
    return contacts
        .where((contact) =>
            contact.firstName.toLowerCase().startsWith(normalized))
        .toList();
  }

  /// Search and rank contacts by similarity
  static List<ContactModel> searchContactsByFirstLetter(
    List<ContactModel> contacts,
    String searchQuery,
  ) {
    if (searchQuery.isEmpty) {
      return [];
    }

    final parts = searchQuery.trim().split(RegExp(r'\s+'));
    final firstNameQuery = parts.isNotEmpty ? parts[0] : '';

    if (firstNameQuery.isEmpty) {
      return [];
    }

    // Filter by first letter
    final firstLetter = firstNameQuery[0];
    return filterByFirstLetter(contacts, firstLetter);
  }
}
