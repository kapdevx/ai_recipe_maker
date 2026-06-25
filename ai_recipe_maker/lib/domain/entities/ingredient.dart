class Ingredient {
  final String id;
  final String name;
  final String? imageUrl;
  final bool isSelected;

  const Ingredient({
    required this.id,
    required this.name,
    this.imageUrl,
    this.isSelected = false,
  });

  Ingredient copyWith({
    String? id,
    String? name,
    String? imageUrl,
    bool? isSelected,
  }) {
    return Ingredient(
      id: id ?? this.id,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Ingredient && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Ingredient(id: $id, name: $name)';
}
