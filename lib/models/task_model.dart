class Task {
  final int id;
  final String name;
  final int parentId;
  int order;

  Task({
    required this.id,
    required this.name,
    required this.parentId,
    required this.order,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['indicator_to_mo_id'],
      name: json['name'],
      parentId: json['parent_id'],
      order: json['order'],
    );
  }

  Task copyWith({
    int? id,
    String? name,
    int? parentId,
    int? order,
  }) {
    return Task(
      id: id ?? this.id,
      name: name ?? this.name,
      parentId: parentId ?? this.parentId,
      order: order ?? this.order,
    );
  }
}