class BasicRef {
  final int id;
  final String name;

  const BasicRef({required this.id, required this.name});

  factory BasicRef.fromJson(Map<String, dynamic> j) => BasicRef(
    id: _toInt(j['id']) ?? 0,
    name: (j['name'] ?? '').toString(),
  );

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}

int? _toInt(dynamic v) => v is int ? v : (v is String ? int.tryParse(v) : null);
