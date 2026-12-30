class GfsaLookupItem {
  final int? id;
  final String name;

  GfsaLookupItem({
    required this.id,
    required this.name,
  });

  @override
  String toString() => 'name';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GfsaLookupItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name;

  @override
  int get hashCode => id.hashCode ^ name.hashCode;
}