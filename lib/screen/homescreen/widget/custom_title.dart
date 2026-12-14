import 'package:material_ui/material_ui.dart';
import '../../../widget/logix_section.dart';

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
