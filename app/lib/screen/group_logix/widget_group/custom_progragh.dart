

import 'package:flutter/material.dart';
import 'package:logix_app/Constants.dart';

class Paragraph extends StatelessWidget {
  final String text;

  const Paragraph({Key? key, required this.text}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(10.0),
      child: Text(
        text,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBlack),

        textAlign: TextAlign.justify,
      ),
    );
  }
}