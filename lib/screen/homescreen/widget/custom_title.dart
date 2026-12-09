import 'package:flutter/material.dart';
import 'package:logix_app/widget/logix_section.dart';

class CustomTital extends StatelessWidget {
  const CustomTital({
    super.key, required this.text,
  });
  final String text;
  @override
  Widget build(BuildContext context) {
    return LogixSectionHeader(title: text);
  }
}
