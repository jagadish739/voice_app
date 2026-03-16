import 'package:flutter/material.dart';
import '../models/contact_model.dart';
import '../services/contact_service.dart';
import '../services/search_service.dart';

/// Provider to manage contacts and search state
class ContactProvider extends ChangeNotifier {
  List<ContactModel> _allContacts = [];
  List<SearchResult> _searchResults = [];
  String _searchQuery = '';
  bool _isLoading = false;
  String? _error;

  // Getters
  List<ContactModel> get allContacts => _allContacts;
  List<SearchResult> get searchResults => _searchResults;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Initialize provider by loading all contacts
  Future<void> initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await ContactService.requestContactPermission();
      _allContacts = await ContactService.getAllContacts();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Contacts permission denied. Please allow contacts access in Settings.';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update search query and perform search
  void updateSearchQuery(String query) {
    _searchQuery = query;
    _performSearch();
    notifyListeners();
  }

  /// Clear search and results
  void clearSearch() {
    _searchQuery = '';
    _searchResults = [];
    notifyListeners();
  }

  /// Perform search based on current query
  void _performSearch() {
    if (_searchQuery.trim().isEmpty) {
      _searchResults = [];
      return;
    }

    try {
      _searchResults = SearchService.searchContacts(
        contacts: _allContacts,
        searchQuery: _searchQuery,
        limit: 3,
      );
    } catch (e) {
      _error = 'Search failed: $e';
      _searchResults = [];
    }
  }

  /// Request contact permission
  Future<bool> requestContactPermission() async {
    return await ContactService.requestContactPermission();
  }
}
