import 'package:flutter/material.dart';
import 'package:danhba/features/contacts/presentation/contact_detail_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:danhba/features/contacts/data/supabase_contact_repository.dart';
import 'package:danhba/features/contacts/domain/contact_entity.dart';

class MucUaThich extends StatefulWidget {
  const MucUaThich({super.key});

  @override
  State<MucUaThich> createState() => _MucUaThichState();
}

class _MucUaThichState extends State<MucUaThich> {
  late final SupabaseContactRepository _repo;
  final List<ContactEntity> _favorites = [];
  RealtimeChannel? _channel;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _repo = SupabaseContactRepository(Supabase.instance.client);
    _load();
    _subscribe();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await _repo.list(limit: 300);
      _favorites
        ..clear()
        ..addAll(list.where((e) => e.favorite && !e.deleted));
      setState(() {
        _loading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  void _subscribe() {
    final client = Supabase.instance.client;
    _channel = client.channel('public:contacts:favorites')
      ..onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'contacts',
        callback: (payload) {
          final record = payload.newRecord;
          final entity = SupabaseContactRepository.fromMap(record);
          final idx = _favorites.indexWhere((e) => e.id == entity.id);
          final isFav = entity.favorite && !entity.deleted;
          setState(() {
            if (isFav && idx == -1) {
              _favorites.add(entity);
            } else if (!isFav && idx != -1) {
              _favorites.removeAt(idx);
            } else if (isFav && idx != -1) {
              _favorites[idx] = entity;
            }
          });
        },
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'contacts',
        callback: (payload) {
          final record = payload.newRecord;
          final entity = SupabaseContactRepository.fromMap(record);
          if (entity.favorite && !entity.deleted) {
            setState(() => _favorites.insert(0, entity));
          }
        },
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.delete,
        schema: 'public',
        table: 'contacts',
        callback: (payload) {
          final id = payload.oldRecord['id'] as String?;
          if (id != null) {
            setState(() => _favorites.removeWhere((e) => e.id == id));
          }
        },
      )
      ..subscribe();
  }

  Future<void> _toggle(ContactEntity c) async {
    await _repo.toggleFavorite(c.id, !c.favorite);
    // Realtime update will adjust list; optimistic UI:
    final idx = _favorites.indexWhere((e) => e.id == c.id);
    if (idx != -1) {
      setState(() => _favorites[idx] = c.copyWith(favorite: !c.favorite));
    }
  }

  Future<void> _delete(String id) async {
    await _repo.markDeleted(id);
    setState(() => _favorites.removeWhere((e) => e.id == id));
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
  void dispose() {
    _channel?.unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onBg = theme.colorScheme.onBackground;
    final onBg60 = onBg.withOpacity(0.60);
    final onBg70 = onBg.withOpacity(0.70);
    final dividerColor = onBg.withOpacity(0.12);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mục ưa thích'),
        centerTitle: true,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Lỗi: $_error',
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 8),
                  TextButton(onPressed: _load, child: const Text('Thử lại')),
                ],
              ),
            )
          : _favorites.isEmpty
          ? ListView(
              children: [
                const SizedBox(height: 40),
                Center(
                  child: Text(
                    'Chưa có liên hệ ưa thích',
                    style: TextStyle(color: onBg70),
                  ),
                ),
              ],
            )
          : ListView.separated(
              itemCount: _favorites.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: dividerColor),
              itemBuilder: (context, i) {
                final c = _favorites[i];
                return ListTile(
                  leading: Icon(Icons.person, color: onBg70),
                  title: Text(
                    c.name,
                    style: TextStyle(color: onBg, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    c.phone ?? c.email ?? '',
                    style: TextStyle(color: onBg60),
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      c.favorite ? Icons.star : Icons.star_border,
                      color: c.favorite ? Colors.amber : onBg70,
                    ),
                    onPressed: () => _toggle(c),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ContactDetailPage(contact: c),
                      ),
                    );
                  },
                  onLongPress: () => _confirmDelete(context, c.id),
                );
              },
            ),
    );
  }
}
