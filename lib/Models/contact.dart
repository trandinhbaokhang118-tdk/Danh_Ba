class Contact {
  final String id;
  final String name;
  final String phone;
  final String avatar;
  final bool isFavorite;
  final String note;
  final bool isEmergency;
  final bool isBlocked;

  Contact({
    required this.id,
    required this.name,
    required this.phone,
    required this.avatar,
    required this.isFavorite,
    this.note = '',
    this.isEmergency = false,
    this.isBlocked = false,
  });

  Contact copyWith({
    String? id,
    String? name,
    String? phone,
    String? avatar,
    bool? isFavorite,
    String? note,
    bool? isEmergency,
    bool? isBlocked,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      isFavorite: isFavorite ?? this.isFavorite,
      note: note ?? this.note,
      isEmergency: isEmergency ?? this.isEmergency,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'avatar': avatar,
      'isFavorite': isFavorite,
      'note': note,
      'isEmergency': isEmergency,
      'isBlocked': isBlocked,
    };
  }

  factory Contact.fromMap(String id, Map<String, dynamic> map) {
    return Contact(
      id: id,
      name: (map['name'] ?? '') as String,
      phone: (map['phone'] ?? map['phoneNumber'] ?? '') as String,
      avatar: (map['avatar'] ?? '') as String,
      isFavorite: (map['isFavorite'] ?? false) as bool,
      note: (map['note'] ?? '') as String,
      isEmergency: (map['isEmergency'] ?? false) as bool,
      isBlocked: (map['isBlocked'] ?? false) as bool,
    );
  }
}
