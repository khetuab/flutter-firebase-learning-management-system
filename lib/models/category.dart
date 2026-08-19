class Category {
  final String id;
  final String name;
  final String description;

  Category({
    required this.id,
    required this.name,
    required this.description,
  });

  factory Category.fromMap(String id, Map<String, dynamic> data) => Category(
    id: id,
    name: data['name'],
    description: data['description'],
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'description': description,
  };
}