import 'package:material_ui/material_ui.dart';

class GfsaMenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  final Color color;
  final String? id;

  const GfsaMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    required this.color,
    this.id,
  });

  String get searchableText => '$title $subtitle $route'.toLowerCase();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GfsaMenuItem &&
          runtimeType == other.runtimeType &&
          route == other.route;

  @override
  int get hashCode => route.hashCode;
}
