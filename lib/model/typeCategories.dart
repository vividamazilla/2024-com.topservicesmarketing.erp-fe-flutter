class TypeCategories {
  final int id;
  final String reference;
  final String name; // 确保 name 是非空 String
  final int active;
  final int made;
  final String? revised; // 允许 revised 为空
  final String? purged; // 允许 purged 为空

  TypeCategories({
    required this.id,
    required this.reference,
    required this.name, // 保持为非空 String
    required this.active,
    required this.made,
    this.revised, // 可以为 null
    this.purged, // 可以为 null
  });

  factory TypeCategories.fromJson(Map<String, dynamic> json) {
    return TypeCategories(
      id: json['id'] as int,
      reference: json['reference'] as String,
      name: json['name'] as String, // 提供默认值
      active: json['active'] as int,
      made: json['made'] as int,
      revised: json['revised'] != null
          ? json['revised'].toString()
          : null, // 处理可能为 null 的字段
      purged: json['purged'] != null
          ? json['purged'].toString()
          : null, // 处理可能为 null 的字段 允许为 null
    );
  }
}
