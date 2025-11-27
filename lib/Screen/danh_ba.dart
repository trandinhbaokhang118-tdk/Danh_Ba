import 'package:danhba/features/contacts/presentation/contact_list_view.dart';
import 'package:danhba/features/contacts/presentation/contact_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'danh_sach_lien_lac.dart';
import '../Models/contact_list.dart';
import '../theme_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:danhba/features/contacts/data/supabase_contact_repository.dart';

// Widget cha có trạng thái (StatefulWidget)
class DanhBa extends StatefulWidget {
  const DanhBa({super.key});

  @override
  State<DanhBa> createState() => _DanhBaState();
}

class _DanhBaState extends State<DanhBa> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce; // debounce for external search// 20px sang phải
  String _currentListName = 'Tất cả liên hệ'; // Tên danh sách hiện tại

  bool get _isDark => ThemeController.instance.isDark;
  Color get _bg => _isDark ? Colors.black87 : Colors.white;
  // Removed unused colors after migration
  Color get _iconColor => _isDark ? Colors.white : Colors.black87;

  @override
  void initState() {
    super.initState();
    _restoreCurrentList();
    _seedInitialContacts();
  }

  Future<void> _restoreCurrentList() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      prefs.getString('current_list_id');
      // Firebase removed: ignore persisted list id
    } catch (_) {}
  }

  Future<void> _seedInitialContacts() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        debugPrint('⚠️ User chưa đăng nhập, không thể seed contacts');
        return;
      }
      debugPrint('✅ User ID: $userId - Bắt đầu seed contacts...');
      final repo = SupabaseContactRepository(Supabase.instance.client);
      await repo.seedIfEmpty(userId);
      debugPrint('✅ Seed contacts hoàn tất');
    } catch (e) {
      debugPrint('❌ Lỗi seed contacts: $e');
    }
  }

  // Legacy load/add/delete/toggle removed – handled by Supabase realtime in ContactListView

  // Sắp xếp liên hệ: yêu thích trước rồi theo tên (dùng khi nhận snapshot mới)
  // Ordering logic moved to new architecture

  // Removed legacy controllers; form handled by ContactFormPage

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    // Removed legacy scroll & debounce disposal
    super.dispose();
  }

  // Replace the broken dialog with a clean, localized implementation
  // Legacy add contact dialog removed – use ContactFormPage via FAB

  // Legacy delete confirm removed – handled in detail page

  // Ensure we have a proper build method signature before returning Scaffold
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          // AppBar thay CustomScrollView
          Material(
            color: _bg,
            elevation: 0,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // Header row
                  SizedBox(
                    height: 56,
                    child: Stack(
                      children: [
                        // Back button với label (bên trái)
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          child: TextButton.icon(
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.only(left: 8),
                              minimumSize: const Size(140, 56),
                            ),
                            icon: Icon(
                              Icons.chevron_left,
                              size: 24,
                              color: _iconColor,
                            ),
                            label: Text(
                              'Danh Sách',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: _iconColor,
                              ),
                            ),
                            onPressed: () async {
                              final selected =
                                  await Navigator.push<ContactList>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => DanhSachLienLacScreen(
                                        onSelect: (list) {
                                          setState(
                                            () => _currentListName = list.name,
                                          );
                                        },
                                      ),
                                    ),
                                  );
                              if (selected != null) {
                                setState(
                                  () => _currentListName = selected.name,
                                );
                              }
                            },
                          ),
                        ),
                        // Title - Căn giữa với điều chỉnh vị trí sang phải 20px
                        Positioned.fill(
                          child: Align(
                            alignment: const Alignment(
                              0.0,
                              0,
                            ), // Căn giữa hoàn toàn (0 = giữa)
                            child: Padding(
                              padding: const EdgeInsets.only(
                                left: 20,
                              ), // Dịch sang phải 20px
                              child: Text(
                                _currentListName,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: _isDark ? Colors.white : Colors.black,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ),
                        ),
                        // Theme toggle (bên phải)
                        Positioned(
                          right: 8,
                          top: 0,
                          bottom: 0,
                          child: AnimatedBuilder(
                            animation: ThemeController.instance,
                            builder: (context, _) => IconButton(
                              tooltip: _isDark ? 'Chế độ sáng' : 'Chế độ tối',
                              onPressed: () =>
                                  ThemeController.instance.toggle(),
                              icon: Icon(
                                _isDark ? Icons.light_mode : Icons.dark_mode,
                                color: _iconColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Search bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Tìm kiếm tên, số, email...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: _isDark
                            ? Colors.white.withOpacity(0.06)
                            : Colors.black.withOpacity(0.04),
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: (_isDark ? Colors.white : Colors.black)
                                .withOpacity(0.15),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: (_isDark ? Colors.white : Colors.black)
                                .withOpacity(0.10),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.primary,
                            width: 1.2,
                          ),
                        ),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                              ),
                      ),
                      onChanged: (_) {
                        setState(() {});
                        _searchDebounce?.cancel();
                        _searchDebounce = Timer(
                          const Duration(milliseconds: 320),
                          () {
                            if (mounted) setState(() {});
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Contact list takes remaining space
          Expanded(child: ContactListView(searchText: _searchController.text)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ContactFormPage()),
          );
          if (created == true && mounted) setState(() {});
        },
        icon: const Icon(Icons.add),
        label: const Text('Thêm'),
      ),
    );
  }

  // Legacy buildContactCard removed.
}
