import 'contact_service.dart';
import 'fake_contact_service.dart';

ContactService getContactService() {
  // Firebase removed → dùng service giả lập trong bộ nhớ
  return FakeContactService();
}
