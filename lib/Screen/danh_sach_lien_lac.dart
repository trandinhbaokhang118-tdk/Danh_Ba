import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_page.dart';
import '../Services/contact_list_service.dart';
import '../Models/contact_list.dart';

class DanhSachLienLacScreen extends StatefulWidget {
  final void Function(ContactList list) onSelect;
  const DanhSachLienLacScreen({super.key, required this.onSelect});

  @override
  State<DanhSachLienLacScreen> createState() => _DanhSachLienLacScreenState();
}

class _DanhSachLienLacScreenState extends State<DanhSachLienLacScreen> {
  final _service = ContactListService();
  final _nameCtrl = TextEditingController();

  void _openAccountSheet() {
    final user = FirebaseAuth.instance.currentUser;
    final scheme = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      backgroundColor: scheme.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: scheme.onBackground.withOpacity(0.12),
                  foregroundImage: user?.photoURL != null
                      ? NetworkImage(user!.photoURL!)
                      : null,
                  child: user?.photoURL == null
                      ? Icon(
                          Icons.person,
                          color: scheme.onBackground.withOpacity(0.85),
                          size: 28,
                        )
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  user?.email ?? user?.phoneNumber ?? 'Khách',
                  style: TextStyle(color: scheme.onBackground, fontSize: 16),
                ),
                const SizedBox(height: 20),
                if (user == null)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AuthPage()),
                        );
                      },
                      icon: const Icon(Icons.login),
                      label: const Text('Đăng nhập'),
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await FirebaseAuth.instance.signOut();
                        if (!mounted) return;
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const AuthPage()),
                          (route) => false,
                        );
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text('Đăng xuất'),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _createList() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    await _service.createList(name);
    _nameCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách'),
        actions: [
          GestureDetector(
            onTap: _openAccountSheet,
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.onBackground.withOpacity(0.12),
              foregroundImage:
                  FirebaseAuth.instance.currentUser?.photoURL != null
                  ? NetworkImage(FirebaseAuth.instance.currentUser!.photoURL!)
                  : null,
              child: FirebaseAuth.instance.currentUser?.photoURL == null
                  ? const Icon(Icons.person, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      // background via theme
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameCtrl,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onBackground,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Tên danh sách mới',
                      hintStyle: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onBackground.withOpacity(0.50),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _createList,
                  child: const Text('Tạo'),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ContactList>>(
              stream: _service.watchLists(),
              builder: (context, snapshot) {
                final lists = snapshot.data ?? [];
                if (lists.isEmpty) {
                  return Center(
                    child: Text(
                      'Chưa có danh sách',
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onBackground.withOpacity(0.70),
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: lists.length,
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    color: Theme.of(
                      context,
                    ).colorScheme.onBackground.withOpacity(0.08),
                  ),
                  itemBuilder: (context, index) {
                    final l = lists[index];
                    return ListTile(
                      title: Text(
                        l.name,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onBackground,
                        ),
                      ),
                      subtitle: Text(
                        _providerLabelVi(l.provider),
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onBackground.withOpacity(0.55),
                        ),
                      ),
                      trailing: Icon(
                        Icons.chevron_right,
                        color: Theme.of(
                          context,
                        ).colorScheme.onBackground.withOpacity(0.70),
                      ),
                      onTap: () {
                        widget.onSelect(l);
                        Navigator.pop(context);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

String _providerLabelVi(String code) {
  switch (code.toLowerCase()) {
    case 'local':
      return 'Cục bộ';
    case 'firestore':
      return 'Đám mây';
    default:
      return code; // giữ nguyên nếu không biết
  }
}
