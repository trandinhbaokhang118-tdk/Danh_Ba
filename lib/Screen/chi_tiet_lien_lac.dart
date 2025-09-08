import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Models/contact.dart';
import '../Services/contact_service_factory.dart';
import '../Services/firestore_list_contact_service.dart';
import 'danh_sach_lien_lac.dart';
import '../Reuse/validators.dart';

class ChiTietLienLac extends StatefulWidget {
  final Contact contact;
  const ChiTietLienLac({super.key, required this.contact});

  @override
  State<ChiTietLienLac> createState() => _ChiTietLienLacState();
}

class _ChiTietLienLacState extends State<ChiTietLienLac> {
  late Contact _contact;
  final _service = getContactService();
  bool _editing = false;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _noteCtrl;
  String? _lastListName; // tên danh sách vừa chọn gần nhất

  @override
  void initState() {
    super.initState();
    _contact = widget.contact;
    _nameCtrl = TextEditingController(text: _contact.name);
    _phoneCtrl = TextEditingController(text: _contact.phone);
    _noteCtrl = TextEditingController(text: _contact.note);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveEdits() async {
    final phoneErr = ViValidators.phoneErrorVi(_phoneCtrl.text);
    if (phoneErr != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(phoneErr)));
      return;
    }
    final updated = _contact.copyWith(
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      note: _noteCtrl.text.trim(),
    );
    await _service.updateContact(updated);
    if (!mounted) return;
    setState(() {
      _contact = updated;
      _editing = false;
    });
  }

  Future<void> _call() async {
    final uri = Uri(scheme: 'tel', path: _contact.phone);
    await launchUrl(uri);
  }

  Future<void> _sms() async {
    final uri = Uri(scheme: 'sms', path: _contact.phone);
    await launchUrl(uri);
  }

  Future<void> _video() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tính năng video sẽ cập nhật sau')),
    );
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xoá liên hệ', style: TextStyle(color: Colors.black)),
        content: const Text(
          'Bạn có chắc muốn xoá liên hệ này?',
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
    if (ok == true) {
      await _service.deleteContact(_contact.id);
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _toggleFavorite() async {
    final updated = _contact.copyWith(isFavorite: !_contact.isFavorite);
    await _service.updateFavorite(updated);
    if (!mounted) return;
    setState(() => _contact = updated);
  }

  Future<void> _toggleEmergency() async {
    final updated = _contact.copyWith(isEmergency: !_contact.isEmergency);
    await _service.updateContact(updated);
    if (!mounted) return;
    setState(() => _contact = updated);
  }

  Future<void> _toggleBlocked() async {
    final updated = _contact.copyWith(isBlocked: !_contact.isBlocked);
    await _service.updateContact(updated);
    if (!mounted) return;
    setState(() => _contact = updated);
  }

  Future<void> _addToList() async {
    if (_service is! FirestoreListContactService) return;
    final svc = _service;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DanhSachLienLacScreen(
          onSelect: (list) async {
            await svc.addContactToList(_contact, list.id);
            if (mounted) Navigator.pop(context);
            if (mounted) {
              setState(() => _lastListName = list.name);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Đã thêm vào danh sách: ${list.name}'),
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                await _saveEdits();
              } else {
                setState(() => _editing = true);
              }
            },
          ),
        ],
      ),
      // background from theme
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_lastListName != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 6,
                  horizontal: 12,
                ),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.playlist_add_check,
                      size: 18,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Danh sách: $_lastListName',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onBackground,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _lastListName = null),
                      child: Icon(
                        Icons.close,
                        size: 18,
                        color: Theme.of(
                          context,
                        ).colorScheme.onBackground.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            // Avatar
            CircleAvatar(
              radius: 48,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.primaryContainer.withOpacity(0.25),
              child: Text(
                _contact.name.isNotEmpty ? _contact.name[0].toUpperCase() : '?',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Tên liên lạc dòng đầu
            _editing
                ? TextField(
                    controller: _nameCtrl,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onBackground,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Tên',
                      hintStyle: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onBackground.withOpacity(0.50),
                      ),
                    ),
                  )
                : Text(
                    _contact.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onBackground,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
            const SizedBox(height: 16),
            // Hàng icon: gọi, nhắn, video, xoá
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ActionIcon(icon: Icons.call, label: 'Gọi', onTap: _call),
                _ActionIcon(icon: Icons.sms, label: 'Nhắn', onTap: _sms),
                _ActionIcon(
                  icon: Icons.videocam,
                  label: 'Gọi video',
                  onTap: _video,
                ),
                _ActionIcon(
                  icon: Icons.delete,
                  label: 'Xoá',
                  onTap: _delete,
                  color: Colors.redAccent,
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Số điện thoại
            Text(
              'Số điện thoại',
              style: TextStyle(
                color: Theme.of(
                  context,
                ).colorScheme.onBackground.withOpacity(0.70),
              ),
            ),
            _editing
                ? TextField(
                    controller: _phoneCtrl,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onBackground,
                    ),
                  )
                : Text(
                    _contact.phone,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 16,
                    ),
                  ),
            const SizedBox(height: 12),
            // Ghi chú
            Text(
              'Ghi chú',
              style: TextStyle(
                color: Theme.of(
                  context,
                ).colorScheme.onBackground.withOpacity(0.70),
              ),
            ),
            _editing
                ? TextField(
                    controller: _noteCtrl,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onBackground,
                    ),
                    maxLines: 3,
                  )
                : Text(
                    _contact.note.isEmpty ? '(Trống)' : _contact.note,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onBackground,
                      fontSize: 16,
                    ),
                  ),
            const SizedBox(height: 24),
            // Hành động phụ
            _SecondaryAction(
              icon: Icons.send,
              text: 'Gửi tin nhắn',
              onTap: _sms,
              textColor: Theme.of(context).colorScheme.primary,
            ),
            _SecondaryAction(
              icon: Icons.share,
              text: 'Chia sẻ liên hệ',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đang chia sẻ...')),
                );
              },
              textColor: Theme.of(context).colorScheme.primary,
            ),
            _SecondaryAction(
              icon: _contact.isFavorite ? Icons.star : Icons.star_border,
              text: _contact.isFavorite ? 'Bỏ ưa thích' : 'Thêm vào ưa thích',
              onTap: _toggleFavorite,
              textColor: Theme.of(context).colorScheme.primary,
            ),
            _SecondaryAction(
              icon: Icons.warning_amber,
              text: _contact.isEmergency
                  ? 'Bỏ liên hệ khẩn cấp'
                  : 'Liên hệ khẩn cấp',
              onTap: _toggleEmergency,
              textColor: Theme.of(context).colorScheme.primary,
            ),
            _SecondaryAction(
              icon: Icons.block,
              text: _contact.isBlocked ? 'Bỏ chặn người gọi' : 'Chặn người gọi',
              onTap: _toggleBlocked,
              textColor: Colors.red,
            ),
            _SecondaryAction(
              icon: Icons.playlist_add,
              text: 'Thêm vào danh sách',
              onTap: _addToList,
              textColor: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const _ActionIcon({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: CircleAvatar(
            radius: 24,
            backgroundColor: (color ?? Colors.blue).withValues(alpha: 0.2),
            child: Icon(icon, color: color ?? Colors.blue),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}

class _SecondaryAction extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final Color? textColor;
  const _SecondaryAction({
    required this.icon,
    required this.text,
    required this.onTap,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: Theme.of(context).colorScheme.onBackground.withOpacity(0.70),
      ),
      title: Text(
        text,
        style: TextStyle(
          color: textColor ?? Theme.of(context).colorScheme.onBackground,
        ),
      ),
      onTap: onTap,
      tileColor: Theme.of(context).colorScheme.onBackground.withOpacity(0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    );
  }
}
