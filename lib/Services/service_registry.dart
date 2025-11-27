import 'fake_contact_service.dart';
import 'contact_service.dart';

class ServiceRegistry {
  ServiceRegistry._();
  static final ContactService contacts = FakeContactService();
}
