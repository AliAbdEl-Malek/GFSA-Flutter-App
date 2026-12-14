import 'package:material_ui/material_ui.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';


import 'package:html/parser.dart';
class MyWidgetHtmlWithMaxLine extends StatelessWidget {
  final String htmlData;
  final int? maxLines;
  final TextStyle? textStyle;
  final TextOverflow? textOverflow;

  MyWidgetHtmlWithMaxLine({required this.htmlData, this.maxLines, this.textStyle, this.textOverflow });

  @override
  Widget build(BuildContext context) {
    var document = parse(htmlData);
    final String plainText = document.body?.text.trim() ?? '';
    return  Text(
      plainText,
      maxLines: maxLines,
      overflow: textOverflow,
      style:textStyle?? Theme.of(context).textTheme.headlineMedium?.copyWith(
        color: Colors.black.withOpacity(0.8),
        fontSize: 14,
        ),
    );



  }
}
class MyWidgetHtml extends StatelessWidget {
  final String htmlData;
  final int? maxLines;
  final TextStyle? textStyle;
  final TextOverflow? textOverflow;

  MyWidgetHtml({required this.htmlData, this.maxLines, this.textStyle, this.textOverflow });

  @override
  Widget build(BuildContext context) {
    return HtmlWidget(
        htmlData,

        textStyle: TextStyle(color: Colors.black,),



    );
  }
}
