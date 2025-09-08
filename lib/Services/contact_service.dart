import '../Models/contact.dart';

abstract class ContactService {
  Future<List<Contact>> getContacts(); // lấy danh sách liên hê>
  Future<void> addContact(Contact contact); // thêm liên hê>
  Future<void> deleteContact(String id); // xóa liên hê>
  Future<void> updateFavorite(Contact contact);
  Future<void> updateContact(Contact contact);
  // Realtime updates
  Stream<List<Contact>> watchContacts();
}
