import 'package:danhba/Models/contact.dart';
import 'package:danhba/Services/fake_contact_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FakeContactService add/update/delete', () async {
    final svc = FakeContactService();
    final c = Contact(
      id: '1',
      name: 'A',
      phone: '0123',
      avatar: '',
      isFavorite: false,
    );

    await svc.addContact(c);
    var all = await svc.getContacts();
    expect(all.length, 1);

    await svc.updateFavorite(c.copyWith(isFavorite: true));
    all = await svc.getContacts();
    expect(all.first.isFavorite, true);

    await svc.deleteContact('1');
    all = await svc.getContacts();
    expect(all.isEmpty, true);
  });
}
