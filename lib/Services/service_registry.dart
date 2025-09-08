import 'firestore_list_contact_service.dart';

class ServiceRegistry {
  ServiceRegistry._();
  static final FirestoreListContactService contacts =
      FirestoreListContactService();
}
