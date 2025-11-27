class ContactList {
  final String id;
  final String name;
  final String provider; // 'local' | 'google' | 'supabase' | 'device' | 'email'
  final String? parentId; // null nếu là root
  final DateTime? lastSyncedAt; // lần đồng bộ cuối
  final bool isRoot; // đánh dấu danh sách lớn
  final bool centerText; // căn giữa text cho item root

  ContactList({
    required this.id,
    required this.name,
    this.provider = 'local',
    this.parentId,
    this.lastSyncedAt,
    this.isRoot = true,
    this.centerText = true,
  });

  ContactList copyWith({
    String? name,
    String? provider,
    String? parentId,
    DateTime? lastSyncedAt,
    bool? isRoot,
    bool? centerText,
  }) => ContactList(
    id: id,
    name: name ?? this.name,
    provider: provider ?? this.provider,
    parentId: parentId ?? this.parentId,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    isRoot: isRoot ?? this.isRoot,
    centerText: centerText ?? this.centerText,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'provider': provider,
    'parentId': parentId,
    'lastSyncedAt': lastSyncedAt?.toIso8601String(),
    'isRoot': isRoot,
    'centerText': centerText,
  };

  factory ContactList.fromMap(String id, Map<String, dynamic> map) =>
      ContactList(
        id: id,
        name: (map['name'] ?? '') as String,
        provider: (map['provider'] ?? 'local') as String,
        parentId: map['parentId'] as String?,
        lastSyncedAt: map['lastSyncedAt'] != null
            ? DateTime.tryParse(map['lastSyncedAt'] as String)
            : null,
        isRoot: (map['isRoot'] ?? false) as bool,
        centerText: (map['centerText'] ?? false) as bool,
      );
}
