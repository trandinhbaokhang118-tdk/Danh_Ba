// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Contacts';

  @override
  String get listTitle => 'Lists';

  @override
  String get addContact => 'Add';

  @override
  String get addNewContact => 'Add new contact';

  @override
  String get name => 'Name';

  @override
  String get phone => 'Phone';

  @override
  String get searchHint => 'Search contacts...';

  @override
  String get noContacts => 'No contacts';

  @override
  String get confirmDeleteTitle => 'Confirm delete';

  @override
  String get confirmDeleteMessage => 'Are you sure you want to delete this contact?';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';
}
