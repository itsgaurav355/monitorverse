import 'package:flutter/foundation.dart';
import '../models/contact.dart';
import '../services/firebase_service.dart';

/// Provider class for managing contact state
class ContactProvider with ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  List<Contact> _contacts = [];
  bool _isLoading = false;
  String? _error;
  Map<String, int> _stats = {};

  // Getters
  List<Contact> get contacts => _contacts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, int> get stats => _stats;

  /// Load all contacts
  Future<void> loadContacts() async {
    try {
      _setLoading(true);
      _setError(null);

      _contacts = await _firebaseService.getContacts();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  /// Load contact statistics
  Future<void> loadStats() async {
    try {
      _stats = await _firebaseService.getContactStats();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading stats: $e');
    }
  }

  /// Search contacts
  Future<void> searchContacts(String query) async {
    if (query.isEmpty) {
      await loadContacts();
      return;
    }

    try {
      _setLoading(true);
      _setError(null);

      _contacts = await _firebaseService.searchContacts(query);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  /// Add a new contact
  Future<bool> addContact(Contact contact) async {
    try {
      _setError(null);
      await _firebaseService.addContact(contact);
      await loadContacts(); // Refresh the list
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  /// Update an existing contact
  Future<bool> updateContact(Contact contact) async {
    try {
      _setError(null);
      await _firebaseService.updateContact(contact);
      await loadContacts(); // Refresh the list
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  /// Delete a contact
  Future<bool> deleteContact(String id) async {
    try {
      _setError(null);
      await _firebaseService.deleteContact(id);
      _contacts.removeWhere((contact) => contact.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  /// Get contact by ID
  Contact? getContactById(String id) {
    try {
      return _contacts.firstWhere((contact) => contact.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Clear all data
  void clear() {
    _contacts.clear();
    _stats.clear();
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error state
  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  /// Refresh data
  Future<void> refresh() async {
    await Future.wait([loadContacts(), loadStats()]);
  }
}
