import 'package:cloud_firestore/cloud_firestore.dart';
import '../Models/contact.dart';
import 'contact_service.dart';
import 'dart:async';

/// Lưu danh bạ vào Firestore theo cấu trúc:
/// contact (collection)
///  └─ listcontact (document)
///     └─ items (subcollection, mỗi liên hệ là 1 document)
class FirestoreListContactService implements ContactService {
  final _firestore = FirebaseFirestore.instance;
  String _listId = 'default';

  /// Cho phép thay đổi danh sách hiện tại
  void setCurrentList(String listId) {
    _listId = listId.isEmpty ? 'default' : listId;
    // Thử migrate dữ liệu cũ (items_<listId>) sang cấu trúc mới nếu cần
    _migrateOldIfNeeded(_listId);
  }

  /// Đường dẫn mới: contact/listcontact/lists/\<listId\>/items
  CollectionReference<Map<String, dynamic>> get _items => _firestore
      .collection('contact')
      .doc('listcontact')
      .collection('lists')
      .doc(_listId)
      .collection('items');

  /// Truy cập items theo listId khác (phục vụ thêm vào danh sách)
  CollectionReference<Map<String, dynamic>> _itemsOf(String listId) =>
      _firestore
          .collection('contact')
          .doc('listcontact')
          .collection('lists')
          .doc(listId)
          .collection('items');

  /// Đường dẫn cũ: contact/listcontact/items_\<listId\>
  CollectionReference<Map<String, dynamic>> _oldItems(String listId) =>
      _firestore
          .collection('contact')
          .doc('listcontact')
          .collection('items_$listId');

  Future<void> _migrateOldIfNeeded(String listId) async {
    try {
      // Nếu cấu trúc mới đã có dữ liệu, bỏ qua
      final newHasAny = await _items.limit(1).get();
      if (newHasAny.docs.isNotEmpty) return;

      final oldSnap = await _oldItems(listId).get();
      if (oldSnap.docs.isEmpty) return;

      // Sao chép sang cấu trúc mới, giữ nguyên id nếu có
      final batch = _firestore.batch();
      for (final d in oldSnap.docs) {
        final data = d.data();
        final newDocRef = _items.doc(d.id);
        batch.set(newDocRef, data, SetOptions(merge: true));
      }
      await batch.commit();

      // Xoá dữ liệu cũ để gọn gàng (tuỳ chọn)
      final delBatch = _firestore.batch();
      for (final d in oldSnap.docs) {
        delBatch.delete(d.reference);
      }
      await delBatch.commit();
    } catch (_) {
      // Bỏ qua lỗi migrate để không chặn người dùng
    }
  }

  @override
  Future<List<Contact>> getContacts() async {
    final snap = await _items.get();
    return snap.docs.map((doc) {
      final map = doc.data();
      return Contact.fromMap(doc.id, map);
    }).toList();
  }

  @override
  Future<void> addContact(Contact contact) async {
    await _items.add(contact.toMap());
  }

  @override
  Future<void> deleteContact(String id) async {
    await _items.doc(id).delete();
  }

  @override
  Future<void> updateFavorite(Contact contact) async {
    await _items.doc(contact.id).update({'isFavorite': contact.isFavorite});
  }

  @override
  Future<void> updateContact(Contact contact) async {
    await _items.doc(contact.id).update(contact.toMap());
  }

  @override
  Stream<List<Contact>> watchContacts() {
    return _items.snapshots().map((snap) {
      return snap.docs.map((doc) {
        final map = doc.data();
        return Contact.fromMap(doc.id, map);
      }).toList();
    });
  }

  /// Thêm bản sao liên hệ vào danh sách khác (không xoá ở danh sách hiện tại)
  Future<void> addContactToList(Contact contact, String listId) async {
    await _itemsOf(listId).add(contact.toMap());
  }
}
