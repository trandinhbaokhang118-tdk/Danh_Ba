class ContactList {
  final String id;
  final String name;
  final String provider; // e.g. 'cloud' | 'device'
  ContactList({required this.id, required this.name, this.provider = 'cloud'});

  Map<String, dynamic> toMap() => {'name': name, 'provider': provider};

  factory ContactList.fromMap(String id, Map<String, dynamic> map) =>
      ContactList(
        id: id,
        name: (map['name'] ?? '') as String,
        provider: (map['provider'] ?? 'cloud') as String,
      );
}
