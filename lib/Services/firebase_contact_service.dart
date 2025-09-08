import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../Models/contact.dart';
import 'contact_service.dart';

class FirebaseContactService implements ContactService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  CollectionReference get _col => _firestore.collection('contacts');

  String? get _uid => _auth.currentUser?.uid;

  @override
  Future<List<Contact>> getContacts() async {
    try {
      final uid = _uid;
      Query query = _col;
      if (uid != null) {
        query = query.where('userId', isEqualTo: uid);
      }
      final snap = await query.get();
      return snap.docs.map((doc) {
        final map = doc.data() as Map<String, dynamic>;
        // map keys may be inconsistent; provide safe defaults
        return Contact(
          id: doc.id,
          name: (map['name'] ?? '') as String,
          phone: (map['phone'] ?? map['phoneNumber'] ?? '') as String,
          avatar: (map['avatar'] ?? '') as String,
          isFavorite: (map['isFavorite'] ?? false) as bool,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> addContact(Contact contact) async {
    final uid = _uid;
    final payload = {...contact.toMap(), if (uid != null) 'userId': uid};
    await _col.add(payload);
  }

  @override
  Future<void> deleteContact(String id) async {
    await _col.doc(id).delete();
  }

  @override
  Future<void> updateFavorite(Contact contact) async {
    await _col.doc(contact.id).update({'isFavorite': contact.isFavorite});
  }

  @override
  Future<void> updateContact(Contact contact) async {
    await _col.doc(contact.id).update(contact.toMap());
  }

  @override
  Stream<List<Contact>> watchContacts() {
    final uid = _uid;
    Query query = _col;
    if (uid != null) {
      query = query.where('userId', isEqualTo: uid);
    }
    return query.snapshots().map(
      (snap) => snap.docs.map((doc) {
        final map = doc.data() as Map<String, dynamic>;
        return Contact(
          id: doc.id,
          name: (map['name'] ?? '') as String,
          phone: (map['phone'] ?? map['phoneNumber'] ?? '') as String,
          avatar: (map['avatar'] ?? '') as String,
          isFavorite: (map['isFavorite'] ?? false) as bool,
        );
      }).toList(),
    );
  }
}
