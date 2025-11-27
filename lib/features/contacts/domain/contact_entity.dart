import 'package:meta/meta.dart';

@immutable
class ContactEntity {
  final String id;
  final String userId;
  final String name;
  final String? phone;
  final String? email;
  final String? note;
  final bool favorite;
  final String? avatarUrl;
  final DateTime updatedAt;
  final bool deleted;
  final bool emergency;
  final bool blocked;

  const ContactEntity({
    required this.id,
    required this.userId,
    required this.name,
    this.phone,
    this.email,
    this.note,
    this.favorite = false,
    this.avatarUrl,
    required this.updatedAt,
    this.deleted = false,
    this.emergency = false,
    this.blocked = false,
  });

  ContactEntity copyWith({
    String? name,
    String? phone,
    String? email,
    String? note,
    bool? favorite,
    String? avatarUrl,
    DateTime? updatedAt,
    bool? deleted,
    bool? emergency,
    bool? blocked,
  }) => ContactEntity(
    id: id,
    userId: userId,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    note: note ?? this.note,
    favorite: favorite ?? this.favorite,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    emergency: emergency ?? this.emergency,
    blocked: blocked ?? this.blocked,
  );
}
