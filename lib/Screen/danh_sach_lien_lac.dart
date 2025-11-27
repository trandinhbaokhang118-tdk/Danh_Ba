import 'package:flutter/material.dart';
// Firebase removed – temporary local list picker
import '../Models/contact_list.dart';
import '../theme_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DanhSachLienLacScreen extends StatefulWidget {
  final void Function(ContactList list) onSelect;
  const DanhSachLienLacScreen({super.key, required this.onSelect});

  @override
  State<DanhSachLienLacScreen> createState() => _DanhSachLienLacScreenState();
}

class _DanhSachLienLacScreenState extends State<DanhSachLienLacScreen> {
  final _nameCtrl = TextEditingController();
  final _listCtrl = ScrollController();
  int _lastCount = 0;
  bool _creating = false;
  final List<ContactList> _localLists = <ContactList>[];
  String? _expandedId; // track expanded root to show sublists

  void _openAccountSheet() {}

  @override
  void dispose() {
    _nameCtrl.dispose();
    _listCtrl.dispose();
    super.dispose();
  }

  Future<void> _createList() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _creating = true);
    try {
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      _localLists.add(ContactList(id: id, name: name, provider: 'local'));
      _nameCtrl.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã tạo danh sách')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi tạo danh sách: $e')));
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final isDark = ThemeController.instance.isDark;
    return Scaffold(
      appBar: AppBar(
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Quay lại',
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: null,
        centerTitle: true,
        flexibleSpace: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: Align(
                  alignment: const Alignment(0.0, 0),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 0),
                    child: const Text(
                      'Danh sách',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Chế độ sáng' : 'Chế độ tối',
            onPressed: () => ThemeController.instance.toggle(),
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          IconButton(
            tooltip: 'Tài khoản',
            onPressed: _openAccountSheet,
            icon: const Icon(Icons.person_outline),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Profile header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Hero(
                  tag: 'current-user-avatar',
                  child: CircleAvatar(
                    radius: 32,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primaryContainer,
                    backgroundImage: (user?.userMetadata?['avatar_url'] != null)
                        ? NetworkImage(user!.userMetadata!['avatar_url'])
                        : null,
                    child: (user?.userMetadata?['avatar_url'] == null)
                        ? Text(
                            (user?.email ?? 'U')[0].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.userMetadata?['full_name'] ??
                            (user?.email ?? 'Người dùng'),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.email ?? '—',
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _ProfileActionButton(
                            icon: Icons.edit,
                            label: 'Sửa',
                            onTap: () {},
                          ),
                          _ProfileActionButton(
                            icon: Icons.logout,
                            label: 'Đăng xuất',
                            onTap: () async {
                              await Supabase.instance.client.auth.signOut();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Đã đăng xuất')),
                              );
                            },
                          ),
                          _ProfileActionButton(
                            icon: Icons.sync,
                            label: 'Đồng bộ',
                            onTap: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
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
                  onPressed: _creating ? null : _createList,
                  child: _creating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Tạo'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                // Root list với ListTile nằm ngang
                final rootList = ContactList(
                  id: 'root',
                  name: 'Tất cả liên hệ',
                  provider: 'supabase',
                  isRoot: true,
                  lastSyncedAt: DateTime.now(),
                );
                final syncedSubLists = [
                  ContactList(
                    id: 'google-1',
                    name: 'Google Contacts',
                    provider: 'google',
                    parentId: 'root',
                    lastSyncedAt: DateTime.now(),
                  ),
                  ContactList(
                    id: 'email-1',
                    name: 'Email Contacts',
                    provider: 'email',
                    parentId: 'root',
                    lastSyncedAt: DateTime.now().subtract(
                      const Duration(hours: 3),
                    ),
                  ),
                  ContactList(
                    id: 'cloud-1',
                    name: 'Cloud Backup',
                    provider: 'supabase',
                    parentId: 'root',
                    lastSyncedAt: DateTime.now().subtract(
                      const Duration(days: 1),
                    ),
                  ),
                ];
                final lists = [rootList, ..._localLists];
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  if (lists.length > _lastCount && _listCtrl.hasClients) {
                    _listCtrl.animateTo(
                      _listCtrl.position.maxScrollExtent,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  }
                  _lastCount = lists.length;
                });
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
                return ListView.builder(
                  controller: _listCtrl,
                  itemCount:
                      lists.length +
                      (_expandedId == 'root' ? syncedSubLists.length : 0),
                  itemBuilder: (context, index) {
                    ContactList l;
                    bool isSublist = false;
                    int sublistOffset = 0;

                    if (index == 0) {
                      l = lists[0]; // root
                    } else if (_expandedId == 'root' &&
                        index <= syncedSubLists.length) {
                      l = syncedSubLists[index - 1];
                      isSublist = true;
                    } else {
                      sublistOffset = _expandedId == 'root'
                          ? syncedSubLists.length
                          : 0;
                      l = lists[index - sublistOffset];
                    }

                    final isRoot = l.isRoot;
                    final isExpanded = _expandedId == l.id;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (index == 0)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                            child: Text(
                              'ĐỒNG BỘ',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    letterSpacing: 1.1,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          )
                        else if (!isSublist &&
                            index ==
                                1 +
                                    (_expandedId == 'root'
                                        ? syncedSubLists.length
                                        : 0))
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                            child: Text(
                              'CỤC BỘ',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    letterSpacing: 1.1,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        Card(
                          margin: EdgeInsets.only(
                            left: isSublist ? 32 : 12,
                            right: 12,
                            top: 6,
                            bottom: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isRoot
                                  ? Theme.of(context).colorScheme.primary
                                  : isSublist
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.secondaryContainer
                                  : Theme.of(
                                      context,
                                    ).colorScheme.tertiaryContainer,
                              child: Icon(
                                isRoot
                                    ? Icons.layers
                                    : isSublist
                                    ? _getProviderIcon(l.provider)
                                    : Icons.list_alt,
                                size: isSublist ? 18 : 24,
                                color: isRoot ? Colors.white : null,
                              ),
                            ),
                            title: Text(
                              l.name,
                              style: TextStyle(
                                fontWeight: isRoot
                                    ? FontWeight.w600
                                    : isSublist
                                    ? FontWeight.w400
                                    : FontWeight.w500,
                                fontSize: isSublist ? 14 : 16,
                              ),
                            ),
                            subtitle: Text(
                              isRoot
                                  ? 'Bao gồm tất cả liên hệ từ các nguồn'
                                  : isSublist
                                  ? 'Đồng bộ ${_formatLastSync(l.lastSyncedAt)}'
                                  : _providerLabelVi(l.provider),
                              style: TextStyle(fontSize: isSublist ? 12 : 14),
                            ),
                            trailing: isRoot
                                ? Icon(
                                    isExpanded
                                        ? Icons.expand_less
                                        : Icons.expand_more,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onBackground.withOpacity(0.6),
                                  )
                                : Icon(
                                    Icons.chevron_right,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onBackground.withOpacity(0.6),
                                  ),
                            onTap: isRoot
                                ? () {
                                    setState(() {
                                      _expandedId = isExpanded ? null : l.id;
                                    });
                                  }
                                : () {
                                    widget.onSelect(l);
                                    Navigator.pop(context);
                                  },
                          ),
                        ),
                      ],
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

IconData _getProviderIcon(String provider) {
  switch (provider.toLowerCase()) {
    case 'google':
      return Icons.cloud;
    case 'email':
      return Icons.email;
    case 'supabase':
      return Icons.cloud_sync;
    default:
      return Icons.folder;
  }
}

String _formatLastSync(DateTime? lastSync) {
  if (lastSync == null) return 'chưa đồng bộ';
  final diff = DateTime.now().difference(lastSync);
  if (diff.inMinutes < 1) return 'vừa xong';
  if (diff.inHours < 1) return '${diff.inMinutes} phút trước';
  if (diff.inDays < 1) return '${diff.inHours} giờ trước';
  return '${diff.inDays} ngày trước';
}

String _providerLabelVi(String code) {
  switch (code.toLowerCase()) {
    case 'local':
      return 'Cục bộ';
    case 'firestore':
      return 'Đám mây';
    default:
      return code;
  }
}

class _ProfileActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ProfileActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Theme.of(
            context,
          ).colorScheme.surfaceContainerHighest.withOpacity(0.6),
          border: Border.all(
            color: Theme.of(
              context,
            ).colorScheme.outlineVariant.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
