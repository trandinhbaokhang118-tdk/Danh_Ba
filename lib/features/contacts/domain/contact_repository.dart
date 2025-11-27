import 'contact_entity.dart';

abstract class ContactRepository {
  Future<List<ContactEntity>> list({
    int limit = 50,
    int offset = 0,
    String? search,
  });
  Future<ContactEntity> get(String id);
  Future<ContactEntity> create(ContactEntity draft);
  Future<ContactEntity> update(ContactEntity contact);
  Future<void> markDeleted(String id);
  Future<void> toggleFavorite(String id, bool value);
  Future<void> toggleEmergency(String id, bool value);
  Future<void> toggleBlocked(String id, bool value);
  Future<void> sync();
}
