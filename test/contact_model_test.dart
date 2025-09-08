import 'package:danhba/Models/contact.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Contact fromMap/toMap roundtrip', () {
    final c = Contact(
      id: '1',
      name: 'A',
      phone: '0123',
      avatar: '',
      isFavorite: true,
      note: 'note',
      isEmergency: true,
      isBlocked: false,
    );
    final map = c.toMap();
    final c2 = Contact.fromMap('1', map);
    expect(c2.name, 'A');
    expect(c2.phone, '0123');
    expect(c2.isFavorite, true);
    expect(c2.note, 'note');
    expect(c2.isEmergency, true);
    expect(c2.isBlocked, false);
  });
}
