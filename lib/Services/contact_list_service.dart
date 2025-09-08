import 'package:cloud_firestore/cloud_firestore.dart';
import '../Models/contact_list.dart';

/// Service quản lý các "Danh sách" (nhóm danh bạ) lưu trên đám mây (Firestore)
/// Cấu trúc: contact (collection) / lists (subcollection of doc 'listcontact')
class ContactListService {
  final _firestore = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _lists =>
      _firestore.collection('contact').doc('listcontact').collection('lists');

  Stream<List<ContactList>> watchLists() => _lists.snapshots().map(
    (snap) =>
        snap.docs.map((d) => ContactList.fromMap(d.id, d.data())).toList(),
  );

  Future<List<ContactList>> getLists() async {
    final snap = await _lists.get();
    return snap.docs.map((d) => ContactList.fromMap(d.id, d.data())).toList();
  }

  Future<String> createList(String name, {String provider = 'cloud'}) async {
    final doc = await _lists.add({'name': name, 'provider': provider});
    return doc.id;
  }

  Future<void> renameList(String id, String name) async {
    await _lists.doc(id).update({'name': name});
  }

  Future<void> deleteList(String id) async {
    // Optionally: also delete items under items_{listId}
    await _lists.doc(id).delete();
  }
}
