import 'package:flutter/material.dart';
import 'package:danhba/Models/contact.dart';
import '../Services/contact_service_factory.dart';
import 'chi_tiet_lien_lac.dart';

class MucUaThich extends StatefulWidget {
  const MucUaThich({super.key});

  @override
  State<MucUaThich> createState() => _MucUaThichState();
}

class _MucUaThichState extends State<MucUaThich> {
  final _service = getContactService();
  late final Stream<List<Contact>> _stream = _service.watchContacts();

  Future<void> _toggle(Contact c) async {
    final updated = Contact(
      id: c.id,
      name: c.name,
      phone: c.phone,
      avatar: c.avatar,
      isFavorite: !c.isFavorite,
    );
    await _service.updateFavorite(updated);
  }

  Future<void> _delete(String id) async {
    await _service.deleteContact(id);
  }

  Future<void> _confirmDelete(BuildContext context, String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Xác nhận xoá',
          style: TextStyle(color: Colors.black),
        ),
        content: const Text(
          'Bạn có chắc muốn xoá liên hệ này?',
          style: TextStyle(color: Colors.black),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Huỷ', style: TextStyle(color: Colors.black)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xoá', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true) await _delete(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mục ưa thích'),
        centerTitle: true,
        elevation: 0,
      ),
      // Use scaffold background from theme
      body: StreamBuilder<List<Contact>>(
        stream: _stream,
        builder: (context, snapshot) {
          final theme = Theme.of(context);
          final onBg = theme.colorScheme.onBackground;
          final onBg60 = onBg.withOpacity(0.60);
          final onBg70 = onBg.withOpacity(0.70);
          final dividerColor = onBg.withOpacity(0.12);
          final favs =
              (snapshot.data ?? const <Contact>[])
                  .where((c) => c.isFavorite)
                  .toList()
                ..sort(
                  (a, b) =>
                      a.name.toLowerCase().compareTo(b.name.toLowerCase()),
                );
          if (favs.isEmpty) {
            return ListView(
              children: [
                const SizedBox(height: 40),
                Center(
                  child: Text(
                    'Chưa có liên hệ ưa thích',
                    style: TextStyle(color: onBg70),
                  ),
                ),
              ],
            );
          }
          return ListView.separated(
            itemCount: favs.length,
            separatorBuilder: (_, _) => Divider(height: 1, color: dividerColor),
            itemBuilder: (context, i) {
              final c = favs[i];
              return ListTile(
                leading: Icon(Icons.person, color: onBg70),
                title: Text(
                  c.name,
                  style: TextStyle(color: onBg, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(c.phone, style: TextStyle(color: onBg60)),
                trailing: IconButton(
                  icon: Icon(
                    c.isFavorite ? Icons.star : Icons.star_border,
                    color: c.isFavorite ? Colors.amber : onBg70,
                  ),
                  onPressed: () => _toggle(c),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChiTietLienLac(contact: c),
                    ),
                  );
                },
                onLongPress: () => _confirmDelete(context, c.id),
              );
            },
          );
        },
      ),
    );
  }
}
