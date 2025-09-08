import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import '../Models/contact.dart';
import 'contact_service.dart';

class RealtimeContactService implements ContactService {
  final FirebaseDatabase _db;
  final FirebaseAuth _auth;
  RealtimeContactService({required String dbUrl})
    : _db = FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: dbUrl,
      ),
      _auth = FirebaseAuth.instance;

  DatabaseReference get _root => _db.ref();

  String? get _uid => _auth.currentUser?.uid;

  DatabaseReference _userContactsRef() {
    final uid = _uid;
    if (uid == null) {
      return _root.child('publicContacts');
    }
    return _root.child('users').child(uid).child('contacts');
  }

  @override
  Future<List<Contact>> getContacts() async {
    final snap = await _userContactsRef().get();
    if (!snap.exists) return [];
    final map = Map<String, dynamic>.from(snap.value as Map);
    return map.entries.map((e) {
      final v = Map<String, dynamic>.from(e.value as Map);
      return Contact(
        id: e.key,
        name: (v['name'] ?? '') as String,
        phone: (v['phone'] ?? v['phoneNumber'] ?? '') as String,
        avatar: (v['avatar'] ?? '') as String,
        isFavorite: (v['isFavorite'] ?? false) as bool,
      );
    }).toList();
  }

  @override
  Future<void> addContact(Contact contact) async {
    final ref = _userContactsRef().push();
    await ref.set(contact.toMap());
  }

  @override
  Future<void> deleteContact(String id) async {
    await _userContactsRef().child(id).remove();
  }

  @override
  Future<void> updateFavorite(Contact contact) async {
    await _userContactsRef().child(contact.id).update({
      'isFavorite': contact.isFavorite,
    });
  }

  @override
  Future<void> updateContact(Contact contact) async {
    await _userContactsRef().child(contact.id).update(contact.toMap());
  }

  @override
  Stream<List<Contact>> watchContacts() {
    return _userContactsRef().onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return <Contact>[];
      final map = Map<String, dynamic>.from(data as Map);
      return map.entries.map((e) {
        final v = Map<String, dynamic>.from(e.value as Map);
        return Contact(
          id: e.key,
          name: (v['name'] ?? '') as String,
          phone: (v['phone'] ?? v['phoneNumber'] ?? '') as String,
          avatar: (v['avatar'] ?? '') as String,
          isFavorite: (v['isFavorite'] ?? false) as bool,
        );
      }).toList();
    });
  }
}
