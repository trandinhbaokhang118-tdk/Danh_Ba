import 'package:danhba/Models/contact.dart';
import 'package:danhba/Services/contact_service.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'chi_tiet_lien_lac.dart';
import '../Services/contact_service_factory.dart'; // mô phòng chạy lại trên window
import 'danh_sach_lien_lac.dart';
import 'package:danhba/Services/firestore_list_contact_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:danhba/l10n/app_localizations.dart';
import '../Reuse/validators.dart';
import '../theme_controller.dart';

// Widget cha có trạng thái (StatefulWidget)
class DanhBa extends StatefulWidget {
  const DanhBa({super.key});

  @override
  State<DanhBa> createState() => _DanhBaState();
}

class _DanhBaState extends State<DanhBa> {
  // Danh sách mock cũ đã bỏ, chuyển sang dùng danhSach từ service

  // hàm xây dụng mock cho window:"
  late final ContactService contactService;
  List<Contact> danhSach = [];
  Stream<List<Contact>>? _stream;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final Map<String, GlobalKey> _letterKeys = {};
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  bool get _isDark => ThemeController.instance.isDark;
  Color get _bg => _isDark ? Colors.black87 : Colors.white;
  Color get _cardBg => _isDark ? Colors.black87 : Colors.white;
  Color get _primaryText => _isDark ? Colors.white : Colors.black;
  Color get _hintText => _isDark ? Colors.white70 : Colors.black54;
  Color get _searchFill => _isDark ? Colors.black54 : Colors.grey.shade200;
  Color get _dividerLetter => _isDark ? Colors.white70 : Colors.blueGrey;
  Color get _iconColor => _isDark ? Colors.white : Colors.black87;
  Color get _favoriteOn => _isDark ? Colors.yellow : Colors.orange;
  Color get _favoriteOff => _isDark ? Colors.white70 : Colors.grey.shade500;

  @override
  void initState() {
    super.initState();
    contactService = getContactService();
    _restoreCurrentList().then((_) {
      loadDanhBa();
      setState(() {
        _stream = contactService.watchContacts();
      });
    });
  }

  Future<void> _restoreCurrentList() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final listId = prefs.getString('current_list_id');
      final svc = contactService;
      if (listId != null && svc is FirestoreListContactService) {
        svc.setCurrentList(listId);
      }
    } catch (_) {}
  }

  Future<void> loadDanhBa() async {
    final data = await contactService.getContacts();
    // Sắp xếp: yêu thích trước, sau đó theo tên
    data.sort((a, b) {
      if (a.isFavorite != b.isFavorite) {
        return a.isFavorite ? -1 : 1;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    if (!mounted) return;
    setState(() => danhSach = data);
  }

  Future<void> themContact(Contact c) async {
    await contactService.addContact(c);
    await loadDanhBa();
  }

  Future<void> xoaContact(String id) async {
    await contactService.deleteContact(id);
    await loadDanhBa();
  }

  Future<void> toggleFavorite(Contact c) async {
    final updated = Contact(
      id: c.id,
      name: c.name,
      phone: c.phone,
      avatar: c.avatar,
      isFavorite: !c.isFavorite,
    );
    await contactService.updateFavorite(updated);
    await loadDanhBa();
  }

  // Sắp xếp liên hệ: yêu thích trước rồi theo tên (dùng khi nhận snapshot mới)
  List<Contact> _orderContacts(List<Contact> input) {
    final data = List<Contact>.of(
      input,
    ); // tránh mutate danh sách gốc của snapshot
    data.sort((a, b) {
      if (a.isFavorite != b.isFavorite) {
        return a.isFavorite ? -1 : 1;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return data;
  }

  // Controller để lấy dữ liệu tên và số điện thoại
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // Replace the broken dialog with a clean, localized implementation
  void showAddContactDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Thêm liên hệ mới',
          style: TextStyle(color: Colors.black),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Tên'),
            ),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: 'Số điện thoại'),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              nameController.clear();
              phoneController.clear();
              Navigator.of(context).pop();
            },
            child: const Text('Hủy', style: TextStyle(color: Colors.black)),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text.trim();
              final phone = phoneController.text.trim();
              final err = ViValidators.phoneErrorVi(phone);
              if (err != null) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(err)));
                return;
              }
              if (name.isNotEmpty && phone.isNotEmpty) {
                final newContact = Contact(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: name,
                  phone: phone,
                  avatar: '',
                  isFavorite: false,
                );
                themContact(newContact);
                nameController.clear();
                phoneController.clear();
                Navigator.of(context).pop();
              }
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  Future<void> confirmDelete(BuildContext context, String contactId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Xác nhận xoá',
          style: TextStyle(color: Colors.black),
        ),
        content: const Text(
          'Bạn có chắc chắn muốn xoá liên hệ này không?',
          style: TextStyle(color: Colors.black),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Huỷ', style: TextStyle(color: Colors.black)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xoá', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await xoaContact(contactId);
    }
  }

  // Ensure we have a proper build method signature before returning Scaffold
  @override
  Widget build(BuildContext context) {
    // ...existing code before return...
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 100, // Giảm chiều cao AppBar
        backgroundColor: _bg,
        automaticallyImplyLeading: false, // Không hiện nút back
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hàng 1: Sửa và dấu cộng
            Row(
              children: [
                TextButton(
                  onPressed: () async {
                    // Mở màn hình "Danh sách" để chọn list
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DanhSachLienLacScreen(
                          onSelect: (list) {
                            // Nếu service là FirestoreListContactService: đổi list và reload
                            final svc = contactService;
                            if (svc is FirestoreListContactService) {
                              svc.setCurrentList(list.id);
                            }
                            // Lưu lựa chọn danh sách
                            SharedPreferences.getInstance().then((prefs) {
                              prefs.setString('current_list_id', list.id);
                            });
                          },
                        ),
                      ),
                    );
                    if (!mounted) return;
                    setState(() {
                      _stream = contactService.watchContacts();
                    });
                    await loadDanhBa();
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.arrow_back_ios_new,
                        size: 14,
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Danh sách',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                // Nút chuyển chế độ sáng / tối
                AnimatedBuilder(
                  animation: ThemeController.instance,
                  builder: (context, _) => IconButton(
                    tooltip: _isDark ? 'Chế độ sáng' : 'Chế độ tối',
                    onPressed: () => ThemeController.instance.toggle(),
                    icon: Icon(
                      _isDark ? Icons.light_mode : Icons.dark_mode,
                      color: _iconColor,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.add, color: Colors.blue),
                  onPressed:
                      showAddContactDialog, // Hiển thị dialog thêm liên lạc mới
                ),
              ],
            ),
            const SizedBox(height: 4), // Khoảng cách giữa 2 hàng
            // Đã bỏ tiêu đề dòng 2 theo yêu cầu
          ],
        ),
      ),
      body: _stream == null
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<List<Contact>>(
              stream: _stream,
              builder: (context, snapshot) {
                // Nguồn dữ liệu
                // Lấy dữ liệu nguồn: ưu tiên snapshot mới, fallback danhSach đã cache
                List<Contact> items = snapshot.data != null
                    ? _orderContacts(snapshot.data!)
                    : danhSach;
                // Áp dụng tìm kiếm nhưng KHÔNG sort lại để giữ thứ tự yêu thích trước
                if (_searchQuery.isNotEmpty) {
                  final q = _searchQuery.toLowerCase();
                  items = items.where((c) {
                    final name = c.name.toLowerCase();
                    final phone = c.phone.toLowerCase();
                    return name.contains(q) || phone.contains(q);
                  }).toList();
                }

                // Xây map chữ cái -> key của item đầu tiên
                _letterKeys.clear();
                for (int i = 0; i < items.length; i++) {
                  final letter =
                      (items[i].name.isNotEmpty
                              ? items[i].name.trim()[0].toUpperCase()
                              : '#')
                          .toString();
                  if (!_letterKeys.containsKey(letter)) {
                    _letterKeys[letter] = GlobalKey();
                  }
                }

                final letters = _letterKeys.keys.toList()..sort();

                Widget listContent;
                if (items.isEmpty) {
                  listContent = ListView(
                    controller: _scrollController,
                    children: [
                      const SizedBox(height: 40),
                      Center(
                        child: Text(
                          AppLocalizations.of(context)?.noContacts ??
                              'Chưa có liên hệ',
                          style: TextStyle(
                            color: _isDark ? Colors.white70 : Colors.black54,
                          ),
                        ),
                      ),
                    ],
                  );
                } else {
                  listContent = RefreshIndicator(
                    onRefresh: loadDanhBa,
                    child: ListView.builder(
                      controller: _scrollController,
                      itemCount: items.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          // Thanh tìm kiếm ở đầu danh sách
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                            child: TextField(
                              controller: _searchController,
                              onChanged: (v) {
                                _debounce?.cancel();
                                _debounce = Timer(
                                  const Duration(milliseconds: 250),
                                  () => setState(() => _searchQuery = v),
                                );
                              },
                              // Màu chữ theo chế độ
                              style: TextStyle(color: _primaryText),
                              decoration: InputDecoration(
                                hintText:
                                    AppLocalizations.of(context)?.searchHint ??
                                    'Tìm kiếm liên hệ...',
                                hintStyle: TextStyle(color: _hintText),
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: Colors.white70,
                                ),
                                suffixIcon: _searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: Icon(
                                          Icons.clear,
                                          color: _hintText,
                                        ),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() => _searchQuery = '');
                                        },
                                      )
                                    : null,
                                filled: true,
                                fillColor: _searchFill,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 0,
                                  horizontal: 12,
                                ),
                              ),
                            ),
                          );
                        }
                        final c = items[index - 1];

                        // Gán key cho mục đầu tiên của chữ cái
                        final letter =
                            (c.name.isNotEmpty
                                    ? c.name.trim()[0].toUpperCase()
                                    : '#')
                                .toString();
                        final key = _letterKeys[letter];
                        final isFirstOfLetter =
                            key != null && key.currentContext == null;

                        return Column(
                          key: isFirstOfLetter ? key : null,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (isFirstOfLetter)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  8,
                                  16,
                                  4,
                                ),
                                child: Text(
                                  letter,
                                  style: TextStyle(
                                    color: _dividerLetter,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            buildContactCard(context: context, contact: c),
                          ],
                        );
                      },
                    ),
                  );
                }

                // Xây thanh index chữ cái bên phải
                return Stack(
                  children: [
                    listContent,
                    // Thanh chỉ mục chữ cái bên phải
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: letters
                            .map(
                              (ch) => GestureDetector(
                                onTap: () {
                                  // Cuộn đến chữ cái được chọn
                                  final key = _letterKeys[ch];
                                  if (key != null &&
                                      key.currentContext != null) {
                                    Scrollable.ensureVisible(
                                      key.currentContext!,
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.easeInOut,
                                    );
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 2.0,
                                  ),
                                  child: Text(
                                    ch,
                                    style: TextStyle(
                                      color: _dividerLetter,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                );
              },
            ),
      backgroundColor: _bg,
    );
  }

  Widget buildContactCard({
    required BuildContext context,
    required Contact contact,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
            color: _isDark
                ? Colors.black.withValues(alpha: 0.3)
                : Colors.grey.withValues(alpha: 0.15),
            blurRadius: 8.0,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: ListTile(
        title: Text(
          contact.name,
          style: TextStyle(
            color: _primaryText,
            fontWeight: FontWeight.bold,
            fontSize: 16.0,
          ),
        ),
        subtitle: Text(
          contact.phone,
          style: TextStyle(color: _isDark ? Colors.grey : Colors.black54),
        ),
        leading: Icon(Icons.person, color: _iconColor, size: 24.0),
        trailing: IconButton(
          icon: Icon(
            contact.isFavorite ? Icons.star : Icons.star_border,
            color: contact.isFavorite ? _favoriteOn : _favoriteOff,
            size: 24.0,
          ),
          onPressed: () => toggleFavorite(contact),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChiTietLienLac(contact: contact),
            ),
          );
        },
        onLongPress: () => confirmDelete(context, contact.id),
      ),
    );
  }
}
