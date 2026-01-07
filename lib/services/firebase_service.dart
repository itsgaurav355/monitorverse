import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/contact.dart';

/// Service class to handle Firebase operations for contacts
class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _contactsCollection = 'contacts';

  /// Get all contacts as a stream
  Stream<List<Contact>> getContactsStream() {
    return _firestore
        .collection(_contactsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Contact.fromFirestore(doc)).toList(),
        );
  }

  /// Get contacts with pagination
  Future<List<Contact>> getContacts({
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    Query query = _firestore
        .collection(_contactsCollection)
        .orderBy('createdAt', descending: true)
        .limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    final snapshot = await query.get();
    return snapshot.docs.map((doc) => Contact.fromFirestore(doc)).toList();
  }

  /// Get a single contact by ID
  Future<Contact?> getContact(String id) async {
    try {
      final doc = await _firestore
          .collection(_contactsCollection)
          .doc(id)
          .get();
      if (doc.exists) {
        return Contact.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get contact: $e');
    }
  }

  /// Add a new contact
  Future<String> addContact(Contact contact) async {
    try {
      final docRef = await _firestore
          .collection(_contactsCollection)
          .add(contact.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add contact: $e');
    }
  }

  /// Update an existing contact
  Future<void> updateContact(Contact contact) async {
    try {
      await _firestore
          .collection(_contactsCollection)
          .doc(contact.id)
          .update(contact.toMap());
    } catch (e) {
      throw Exception('Failed to update contact: $e');
    }
  }

  /// Delete a contact
  Future<void> deleteContact(String id) async {
    try {
      await _firestore.collection(_contactsCollection).doc(id).delete();
    } catch (e) {
      throw Exception('Failed to delete contact: $e');
    }
  }

  /// Search contacts by name or email
  Future<List<Contact>> searchContacts(String query) async {
    if (query.isEmpty) return [];

    try {
      // Search by name
      final nameQuery = await _firestore
          .collection(_contactsCollection)
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThanOrEqualTo: '$query\uf8ff')
          .get();

      // Search by email
      final emailQuery = await _firestore
          .collection(_contactsCollection)
          .where('email', isGreaterThanOrEqualTo: query)
          .where('email', isLessThanOrEqualTo: '$query\uf8ff')
          .get();

      final Set<String> seenIds = {};
      final List<Contact> results = [];

      // Add name search results
      for (final doc in nameQuery.docs) {
        if (!seenIds.contains(doc.id)) {
          results.add(Contact.fromFirestore(doc));
          seenIds.add(doc.id);
        }
      }

      // Add email search results
      for (final doc in emailQuery.docs) {
        if (!seenIds.contains(doc.id)) {
          results.add(Contact.fromFirestore(doc));
          seenIds.add(doc.id);
        }
      }

      // Sort by creation date
      results.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return results;
    } catch (e) {
      throw Exception('Failed to search contacts: $e');
    }
  }

  /// Get contact statistics
  Future<Map<String, int>> getContactStats() async {
    try {
      final snapshot = await _firestore.collection(_contactsCollection).get();

      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final weekStart = todayStart.subtract(Duration(days: 7));
      final monthStart = DateTime(now.year, now.month, 1);

      int totalContacts = snapshot.docs.length;
      int todayContacts = 0;
      int weekContacts = 0;
      int monthContacts = 0;

      for (final doc in snapshot.docs) {
        final contact = Contact.fromFirestore(doc);

        if (contact.createdAt.isAfter(todayStart)) {
          todayContacts++;
        }
        if (contact.createdAt.isAfter(weekStart)) {
          weekContacts++;
        }
        if (contact.createdAt.isAfter(monthStart)) {
          monthContacts++;
        }
      }

      return {
        'total': totalContacts,
        'today': todayContacts,
        'week': weekContacts,
        'month': monthContacts,
      };
    } catch (e) {
      throw Exception('Failed to get contact stats: $e');
    }
  }
}
