import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/supabase_contact_repository.dart';
import '../domain/contact_entity.dart';

/// Helper to generate consistent avatar color based on name
Color _getAvatarColor(String name) {
  if (name.isEmpty) return Colors.grey;

  final colors = [
    const Color(0xFF1E88E5), // Blue
    const Color(0xFF43A047), // Green
    const Color(0xFFE53935), // Red
    const Color(0xFFFB8C00), // Orange
    const Color(0xFF8E24AA), // Purple
    const Color(0xFF00ACC1), // Cyan
    const Color(0xFFD81B60), // Pink
    const Color(0xFF6D4C41), // Brown
    const Color(0xFF546E7A), // Blue Grey
    const Color(0xFF7CB342), // Light Green
    const Color(0xFFF4511E), // Deep Orange
    const Color(0xFF5E35B1), // Deep Purple
  ];

  final code = name.codeUnitAt(0);
  return colors[code % colors.length];
}

class ContactDetailPage extends StatefulWidget {
  final ContactEntity contact;
  const ContactDetailPage({super.key, required this.contact});

  @override
  State<ContactDetailPage> createState() => _ContactDetailPageState();
}

class _ContactDetailPageState extends State<ContactDetailPage> {
  late ContactEntity _contact;
  late final SupabaseContactRepository _repo;
  bool _editing = false;
  bool _saving = false;
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _picker = ImagePicker();
  bool _uploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    _contact = widget.contact;
    _repo = SupabaseContactRepository(Supabase.instance.client);
    _syncControllers();
  }

  void _syncControllers() {
    _nameCtrl.text = _contact.name;
    _phoneCtrl.text = _contact.phone ?? '';
    _emailCtrl.text = _contact.email ?? '';
    _noteCtrl.text = _contact.note ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _noteCtrl.dispose();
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
      );
      final saved = await _repo.update(updated);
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

  Future<void> _pickAvatar() async {
    if (_uploadingAvatar) return;
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      imageQuality: 80,
    );
    if (picked == null) return;
    setState(() => _uploadingAvatar = true);
    try {
      final userId = _contact.userId;
      final path = 'avatars/$userId/${_contact.id}.jpg';
      await Supabase.instance.client.storage
          .from('public')
          .upload(path, File(picked.path));
      final publicUrl = Supabase.instance.client.storage
          .from('public')
          .getPublicUrl(path);
      final updated = _contact.copyWith(avatarUrl: publicUrl);
      final saved = await _repo.update(updated);
      setState(() => _contact = saved);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi upload avatar: $e')));
    } finally {
      if (mounted) setState(() => _uploadingAvatar = false);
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

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xoá liên hệ'),
        content: const Text('Bạn có chắc muốn xoá liên hệ này?'),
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
      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(_editing ? Icons.check : Icons.edit),
            onPressed: () async {
              if (_editing) {
                await _save();
              } else {
                setState(() => _editing = true);
              }
            },
          ),
          IconButton(icon: const Icon(Icons.delete), onPressed: _delete),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Stack(
                children: [
                  Hero(
                    tag: 'avatar-${_contact.id}',
                    child: CircleAvatar(
                      radius: 64,
                      backgroundColor: _contact.avatarUrl != null
                          ? Colors.transparent
                          : _getAvatarColor(_contact.name),
                      backgroundImage: _contact.avatarUrl != null
                          ? NetworkImage(_contact.avatarUrl!)
                          : null,
                      child: _contact.avatarUrl == null
                          ? Text(
                              _contact.name.isNotEmpty
                                  ? _contact.name[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            )
                          : null,
                    ),
                  ),
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: Material(
                      elevation: 4,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _uploadingAvatar ? null : _pickAvatar,
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: theme.colorScheme.primary,
                          child: _uploadingAvatar
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.camera_alt,
                                  size: 20,
                                  color: Colors.white,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _editing
                ? TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Tên'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : Center(
                    child: Text(
                      _contact.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
            const SizedBox(height: 24),
            if (!_editing) ...[
              _InfoCard(
                icon: Icons.phone_rounded,
                label: 'Số điện thoại',
                value: _contact.phone ?? '(Chưa có)',
                onTap: _contact.phone != null
                    ? () {
                        // TODO: Launch phone call
                      }
                    : null,
              ),
              const SizedBox(height: 12),
              _InfoCard(
                icon: Icons.email_rounded,
                label: 'Email',
                value: _contact.email ?? '(Chưa có)',
                onTap: _contact.email != null
                    ? () {
                        // TODO: Launch email
                      }
                    : null,
              ),
              const SizedBox(height: 12),
              _InfoCard(
                icon: Icons.note_rounded,
                label: 'Ghi chú',
                value: _contact.note ?? '(Trống)',
              ),
            ] else ...[
              TextField(
                controller: _phoneCtrl,
                decoration: const InputDecoration(
                  labelText: 'Số điện thoại',
                  prefixIcon: Icon(Icons.phone_rounded),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_rounded),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú',
                  prefixIcon: Icon(Icons.note_rounded),
                ),
                maxLines: 3,
              ),
            ],
            const Divider(height: 32),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _TagButton(
                  label: _contact.favorite ? 'Bỏ ưa thích' : 'Ưa thích',
                  icon: _contact.favorite ? Icons.star : Icons.star_border,
                  onTap: _toggleFavorite,
                  color: Colors.amber,
                ),
                _TagButton(
                  label: _contact.emergency ? 'Bỏ khẩn cấp' : 'Khẩn cấp',
                  icon: Icons.warning_amber,
                  onTap: _toggleEmergency,
                  color: Colors.orange,
                  active: _contact.emergency,
                ),
                _TagButton(
                  label: _contact.blocked ? 'Bỏ chặn' : 'Chặn',
                  icon: Icons.block,
                  onTap: _toggleBlocked,
                  color: Colors.red,
                  active: _contact.blocked,
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_editing)
              ElevatedButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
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
      ),
    );
  }
}

class _TagButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final bool active;

  const _TagButton({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.color,
    this.active = false,
  });

  @override
  State<_TagButton> createState() => _TagButtonState();
}

class _TagButtonState extends State<_TagButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(20),
            splashColor: widget.color.withOpacity(0.3),
            highlightColor: widget.color.withOpacity(0.1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: widget.active
                    ? widget.color.withOpacity(isDark ? 0.25 : 0.15)
                    : (_hovered
                          ? widget.color.withOpacity(isDark ? 0.15 : 0.08)
                          : widget.color.withOpacity(isDark ? 0.12 : 0.05)),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: widget.active
                      ? widget.color.withOpacity(0.8)
                      : (_hovered
                            ? widget.color.withOpacity(0.6)
                            : widget.color.withOpacity(0.3)),
                  width: widget.active ? 1.5 : 1.0,
                ),
                boxShadow: _hovered
                    ? [
                        BoxShadow(
                          color: widget.color.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(widget.icon, size: 18, color: widget.color),
                  const SizedBox(width: 8),
                  Text(
                    widget.label,
                    style: TextStyle(
                      color: widget.color,
                      fontWeight: widget.active
                          ? FontWeight.w700
                          : FontWeight.w600,
                      fontSize: 14,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Info card with hover effect
class _InfoCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  State<_InfoCard> createState() => _InfoCardState();
}

class _InfoCardState extends State<_InfoCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasAction = widget.onTap != null;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: _hovered && hasAction
              ? theme.colorScheme.primaryContainer.withOpacity(0.3)
              : theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _hovered && hasAction
                ? theme.colorScheme.primary.withOpacity(0.3)
                : theme.dividerColor.withOpacity(0.1),
            width: _hovered && hasAction ? 1.5 : 1.0,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      widget.icon,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.label,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.value,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasAction)
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: theme.colorScheme.onSurface.withOpacity(0.3),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
