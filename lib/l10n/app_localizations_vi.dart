// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Danh Bạ';

  @override
  String get listTitle => 'Danh sách';

  @override
  String get addContact => 'Thêm';

  @override
  String get addNewContact => 'Thêm liên hệ mới';

  @override
  String get name => 'Tên';

  @override
  String get phone => 'Số điện thoại';

  @override
  String get searchHint => 'Tìm kiếm liên hệ...';

  @override
  String get noContacts => 'Chưa có liên hệ';

  @override
  String get confirmDeleteTitle => 'Xác nhận xoá';

  @override
  String get confirmDeleteMessage => 'Bạn có chắc chắn muốn xoá liên hệ này không?';

  @override
  String get cancel => 'Huỷ';

  @override
  String get delete => 'Xoá';
}
