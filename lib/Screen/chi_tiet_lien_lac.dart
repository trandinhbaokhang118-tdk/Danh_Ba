import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:danhba/features/contacts/data/supabase_contact_repository.dart';
import 'package:danhba/features/contacts/domain/contact_entity.dart';

// ChiTietLienLac (modern) sử dụng ContactEntity từ Supabase thay vì model cũ
class ChiTietLienLac extends StatefulWidget {
  final ContactEntity contact;
  const ChiTietLienLac({super.key, required this.contact});
  @override
  State<ChiTietLienLac> createState() => _ChiTietLienLacState();
}

class _ChiTietLienLacState extends State<ChiTietLienLac> {
  late ContactEntity _contact;
  late final SupabaseContactRepository _repo;
  bool _editing = false;
  bool _saving = false;
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  RealtimeChannel? _channel; // realtime single record subscription

  @override
  void initState() {
    super.initState();
    _contact = widget.contact;
    _repo = SupabaseContactRepository(Supabase.instance.client);
    _syncControllers();
    _subscribeRealtime();
  }

  void _syncControllers() {
    _nameCtrl.text = _contact.name;
    _phoneCtrl.text = _contact.phone ?? '';
    _emailCtrl.text = _contact.email ?? '';
    _noteCtrl.text = _contact.note ?? '';
  }

  void _subscribeRealtime() {
    final client = Supabase.instance.client;
    _channel = client.channel('public:contacts:detail-${_contact.id}')
      ..onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'contacts',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'id',
          value: _contact.id,
        ),
        callback: (payload) {
          final entity = SupabaseContactRepository.fromMap(payload.newRecord);
          if (!mounted) return;
          setState(() {
            _contact = entity;
            if (!_editing) _syncControllers();
          });
        },
      )
      ..subscribe();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _noteCtrl.dispose();
    _channel?.unsubscribe();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final updated = _contact.copyWith(
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
        note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        updatedAt: DateTime.now().toUtc(),
      );
      final saved = await _repo.update(updated);
      if (!mounted) return;
      setState(() {
        _contact = saved;
        _editing = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi lưu: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _call() async {
    final phone = _contact.phone;
    if (phone == null || phone.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: phone);
    await launchUrl(uri);
  }

  Future<void> _sms() async {
    final phone = _contact.phone;
    if (phone == null || phone.isEmpty) return;
    final uri = Uri(scheme: 'sms', path: phone);
    await launchUrl(uri);
  }

  Future<void> _email() async {
    final email = _contact.email;
    if (email == null || email.isEmpty) return;
    final uri = Uri(scheme: 'mailto', path: email);
    await launchUrl(uri);
  }

  Future<void> _share() async {
    final buffer = StringBuffer()
      ..writeln(_contact.name)
      ..writeln(_contact.phone ?? '')
      ..writeln(_contact.email ?? '')
      ..writeln(_contact.note ?? '');
    await Share.share(buffer.toString().trim(), subject: 'Chia sẻ liên hệ');
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xoá liên hệ'),
        content: Text('Bạn có chắc muốn xoá "${_contact.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Huỷ'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xoá', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _repo.markDeleted(_contact.id);
      if (mounted) Navigator.pop(context, _contact.copyWith(deleted: true));
    }
  }

  Future<void> _toggleFavorite() async {
    await _repo.toggleFavorite(_contact.id, !_contact.favorite);
    setState(() => _contact = _contact.copyWith(favorite: !_contact.favorite));
  }

  Future<void> _toggleEmergency() async {
    await _repo.toggleEmergency(_contact.id, !_contact.emergency);
    setState(
      () => _contact = _contact.copyWith(emergency: !_contact.emergency),
    );
  }

  Future<void> _toggleBlocked() async {
    await _repo.toggleBlocked(_contact.id, !_contact.blocked);
    setState(() => _contact = _contact.copyWith(blocked: !_contact.blocked));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, _contact),
        ),
        actions: [
          IconButton(
            tooltip: _editing ? 'Lưu' : 'Sửa',
            icon: Icon(_editing ? Icons.check : Icons.edit),
            onPressed: () async {
              if (_editing) {
                await _save();
              } else {
                setState(() => _editing = true);
              }
            },
          ),
          IconButton(
            tooltip: 'Xoá',
            icon: const Icon(Icons.delete),
            onPressed: _delete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Center(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Hero(
                  tag: 'avatar-${_contact.id}',
                  child: CircleAvatar(
                    radius: 58,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    backgroundImage: _contact.avatarUrl != null
                        ? NetworkImage(_contact.avatarUrl!)
                        : null,
                    child: _contact.avatarUrl == null
                        ? Text(
                            _contact.name.isNotEmpty
                                ? _contact.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                ),
                Positioned(
                  bottom: -4,
                  right: -4,
                  child: _BadgeRow(contact: _contact),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _editing
              ? TextField(
                  controller: _nameCtrl,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Tên',
                  ),
                )
              : Center(
                  child: Text(
                    _contact.name,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
          const SizedBox(height: 12),
          _buildPrimaryActions(theme),
          const SizedBox(height: 24),
          _buildInfoSection(theme),
          const SizedBox(height: 24),
          _buildFlags(theme),
          const SizedBox(height: 28),
          if (_editing)
            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: const Text('Lưu thay đổi'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPrimaryActions(ThemeData theme) {
    final actions = <_QuickAction>[
      _QuickAction(
        icon: Icons.call,
        label: 'Gọi',
        onTap: _call,
        enabled: _contact.phone != null,
      ),
      _QuickAction(
        icon: Icons.sms,
        label: 'Nhắn',
        onTap: _sms,
        enabled: _contact.phone != null,
      ),
      _QuickAction(
        icon: Icons.email,
        label: 'Email',
        onTap: _email,
        enabled: _contact.email != null,
      ),
      _QuickAction(
        icon: Icons.share,
        label: 'Chia sẻ',
        onTap: _share,
        enabled: true,
      ),
    ];
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 18,
      runSpacing: 12,
      children: [
        for (final a in actions)
          Opacity(
            opacity: a.enabled ? 1 : 0.35,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Material(
                  shape: const CircleBorder(),
                  color: theme.colorScheme.primary.withOpacity(0.10),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: a.enabled ? a.onTap : null,
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: Icon(a.icon, color: theme.colorScheme.primary),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(a.label, style: theme.textTheme.labelMedium),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildInfoSection(ThemeData theme) {
    Widget buildEditableField({
      required String label,
      required TextEditingController ctrl,
      int maxLines = 1,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          _editing
              ? TextField(
                  controller: ctrl,
                  maxLines: maxLines,
                  decoration: const InputDecoration(
                    filled: true,
                    fillColor: Colors.transparent,
                    border: OutlineInputBorder(),
                  ),
                )
              : Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.dividerColor.withOpacity(0.18),
                    ),
                  ),
                  child: Text(
                    ctrl.text.isEmpty ? '(Trống)' : ctrl.text,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildEditableField(label: 'Số điện thoại', ctrl: _phoneCtrl),
        const SizedBox(height: 16),
        buildEditableField(label: 'Email', ctrl: _emailCtrl),
        const SizedBox(height: 16),
        buildEditableField(label: 'Ghi chú', ctrl: _noteCtrl, maxLines: 3),
      ],
    );
  }

  Widget _buildFlags(ThemeData theme) {
    final chips = <Widget>[
      _StatusChip(
        active: _contact.favorite,
        color: Colors.amber,
        icon: _contact.favorite ? Icons.star : Icons.star_border,
        label: _contact.favorite ? 'Ưa thích' : 'Thêm ưa thích',
        onTap: _toggleFavorite,
      ),
      _StatusChip(
        active: _contact.emergency,
        color: Colors.orange,
        icon: Icons.warning_amber,
        label: _contact.emergency ? 'Bỏ khẩn cấp' : 'Khẩn cấp',
        onTap: _toggleEmergency,
      ),
      _StatusChip(
        active: _contact.blocked,
        color: Colors.red,
        icon: Icons.block,
        label: _contact.blocked ? 'Bỏ chặn' : 'Chặn',
        onTap: _toggleBlocked,
      ),
    ];
    return Wrap(spacing: 10, runSpacing: 10, children: chips);
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool enabled;
  _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.enabled,
  });
}

class _BadgeRow extends StatelessWidget {
  final ContactEntity contact;
  const _BadgeRow({required this.contact});
  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      if (contact.favorite) _mini('★', Colors.amber),
      if (contact.emergency) _mini('KHẨN', Colors.orange),
      if (contact.blocked) _mini('CHẶN', Colors.redAccent),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return Row(children: items);
  }

  Widget _mini(String text, Color color) => Container(
    margin: const EdgeInsets.only(left: 4),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(0.14),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withOpacity(0.45)),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: 0.5,
      ),
    ),
  );
}

class _StatusChip extends StatelessWidget {
  final bool active;
  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _StatusChip({
    required this.active,
    required this.color,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? color.withOpacity(0.18) : color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: color.withOpacity(active ? 0.8 : 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

// Legacy helper widgets removed (_ActionIcon/_SecondaryAction) – replaced by quick actions & chips.
