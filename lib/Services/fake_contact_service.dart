import 'dart:async';
import '../Models/contact.dart';
import 'contact_service.dart';

class FakeContactService implements ContactService {
  final List<Contact> _contacts = [];
  final _controller = StreamController<List<Contact>>.broadcast();

  @override
  Future<List<Contact>> getContacts() async {
    await Future.delayed(Duration(milliseconds: 500)); // mô phỏng delay
    return _contacts;
  }

  @override
  Future<void> addContact(Contact contact) async {
    _contacts.add(contact);
    _controller.add(List<Contact>.from(_contacts));
  }

  @override
  Future<void> updateFavorite(Contact contact) async {
    int index = _contacts.indexWhere((c) => c.id == contact.id);
    if (index != -1) {
      _contacts[index] = contact;
      _controller.add(List<Contact>.from(_contacts));
    }
  }

  @override
  Future<void> updateContact(Contact contact) async {
    int index = _contacts.indexWhere((c) => c.id == contact.id);
    if (index != -1) {
      _contacts[index] = contact;
      _controller.add(List<Contact>.from(_contacts));
    }
  }

  @override
  Future<void> deleteContact(String id) async {
    _contacts.removeWhere((c) => c.id == id);
    _controller.add(List<Contact>.from(_contacts));
  }

  @override
  Stream<List<Contact>> watchContacts() => _controller.stream;
}
