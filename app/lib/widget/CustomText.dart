

import 'package:flutter/material.dart';
import 'package:logix_app/Constants.dart';

class CustomText extends StatelessWidget {
  const CustomText({
    Key? key, required this.text,  this.textStyle,
  }) : super(key: key);
  final String text;
  final TextStyle ?textStyle;
  @override
  Widget build(BuildContext context) {
    return Text(text,style:textStyle?? Theme.of(context).textTheme.displaySmall!.copyWith(color:kColorsBlack),textAlign: TextAlign.start,overflow: TextOverflow.ellipsis,maxLines: 3,);
  }
}