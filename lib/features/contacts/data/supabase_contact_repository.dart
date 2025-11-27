import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';
import '../domain/contact_entity.dart';
import '../domain/contact_repository.dart';

class SupabaseContactRepository implements ContactRepository {
  final SupabaseClient client;
  final String table;

  SupabaseContactRepository(this.client, {this.table = 'contacts'});
  // Expose public static mapper for realtime usage
  static ContactEntity fromMap(Map<String, dynamic> m) => ContactEntity(
    id: m['id'] as String,
    userId: m['user_id'] as String,
    name: m['name'] as String,
    phone: m['phone'] as String?,
    email: m['email'] as String?,
    note: m['note'] as String?,
    favorite: (m['favorite'] as bool?) ?? false,
    avatarUrl: m['avatar_url'] as String?,
    updatedAt: DateTime.parse(m['updated_at'] as String),
    deleted: (m['deleted'] as bool?) ?? false,
    emergency: (m['emergency'] as bool?) ?? false,
    blocked: (m['blocked'] as bool?) ?? false,
  );

  Map<String, dynamic> _toMap(ContactEntity c) => {
    'id': c.id,
    'user_id': c.userId,
    'name': c.name,
    'phone': c.phone,
    'email': c.email,
    'note': c.note,
    'favorite': c.favorite,
    'avatar_url': c.avatarUrl,
    'updated_at': c.updatedAt.toUtc().toIso8601String(),
    'deleted': c.deleted,
    'emergency': c.emergency,
    'blocked': c.blocked,
  };

  @override
  Future<ContactEntity> create(ContactEntity draft) async {
    final response = await client
        .from(table)
        .insert(_toMap(draft))
        .select()
        .single();
    return fromMap(response);
  }

  @override
  Future<ContactEntity> get(String id) async {
    final data = await client.from(table).select().eq('id', id).maybeSingle();
    if (data == null) throw StateError('Contact not found');
    return fromMap(data);
  }

  @override
  Future<List<ContactEntity>> list({
    int limit = 50,
    int offset = 0,
    String? search,
  }) async {
    var query = client
        .from(table)
        .select()
        .eq('deleted', false)
        .order('updated_at', ascending: false)
        .range(offset, offset + limit - 1);
    if (search != null && search.trim().isNotEmpty) {
      final s = search.trim();
      query = client
          .from(table)
          .select()
          .or('name.ilike.%$s%,phone.ilike.%$s%')
          .eq('deleted', false)
          .order('updated_at', ascending: false)
          .range(offset, offset + limit - 1);
    }
    final data = await query;
    return (data as List)
        .map((e) => fromMap(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> markDeleted(String id) async {
    await client
        .from(table)
        .update({
          'deleted': true,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id);
  }

  @override
  Future<void> toggleFavorite(String id, bool value) async {
    await client
        .from(table)
        .update({
          'favorite': value,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id);
  }

  @override
  Future<void> toggleEmergency(String id, bool value) async {
    await client
        .from(table)
        .update({
          'emergency': value,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id);
  }

  @override
  Future<void> toggleBlocked(String id, bool value) async {
    await client
        .from(table)
        .update({
          'blocked': value,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id);
  }

  @override
  Future<ContactEntity> update(ContactEntity contact) async {
    final response = await client
        .from(table)
        .update(_toMap(contact.copyWith(updatedAt: DateTime.now().toUtc())))
        .eq('id', contact.id)
        .select()
        .single();
    return fromMap(response);
  }

  // Placeholder sync (extend with local cache later)
  @override
  Future<void> sync() async {}

  // Seed default contacts for a user if none exist yet.
  // Idempotent: checks for any existing non-deleted record first.
  Future<void> seedIfEmpty(String userId) async {
    try {
      final existing = await client
          .from(table)
          .select('id')
          .eq('user_id', userId)
          .eq('deleted', false)
          .limit(1);
      if (existing.isNotEmpty) return; // already has data
      final uuid = const Uuid();
      // Use deterministic sample set; you can adjust or localize.
      final sample = [
        {
          'id': uuid.v4(),
          'user_id': userId,
          'name': 'Gia Đình',
          'phone': '0901234567',
          'email': 'family@example.com',
          'note': 'Liên hệ gia đình',
          'favorite': true,
          'avatar_url': null,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
          'deleted': false,
          'emergency': false,
          'blocked': false,
        },
        {
          'id': uuid.v4(),
          'user_id': userId,
          'name': 'Bạn Thân',
          'phone': '0912345678',
          'email': 'bestfriend@example.com',
          'note': 'Bạn thân cấp 3',
          'favorite': true,
          'avatar_url': null,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
          'deleted': false,
          'emergency': false,
          'blocked': false,
        },
        {
          'id': uuid.v4(),
          'user_id': userId,
          'name': 'Công Ty',
          'phone': '02838283828',
          'email': 'hr@company.vn',
          'note': 'Phòng nhân sự',
          'favorite': false,
          'avatar_url': null,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
          'deleted': false,
          'emergency': false,
          'blocked': false,
        },
        {
          'id': uuid.v4(),
          'user_id': userId,
          'name': 'Cứu Hộ 24h',
          'phone': '0939111111',
          'email': null,
          'note': 'Dịch vụ cứu hộ xe',
          'favorite': false,
          'avatar_url': null,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
          'deleted': false,
          'emergency': true,
          'blocked': false,
        },
      ];
      await client.from(table).insert(sample);
    } catch (e) {
      // Silently ignore seeding errors (e.g. RLS) to avoid blocking app start.
      debugPrint('SeedIfEmpty error: $e');
    }
  }
}
