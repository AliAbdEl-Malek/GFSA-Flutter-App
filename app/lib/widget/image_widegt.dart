import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:logix_app/Constants.dart';

class ImageWidget extends StatelessWidget {
  final String imageUrl;

  ImageWidget({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kColorsPrimary,
 
      child: CachedNetworkImage(
        imageUrl:"https://erp.ss4it.com.sa/"+ imageUrl.substring(1),
        placeholder: (context, url) => Container(color: kColorsPrimary,),
        errorWidget: (context, url, error) =>Container(color: kColorsPrimary,),
        fit: BoxFit.contain,

      ),
    );
  }
}
