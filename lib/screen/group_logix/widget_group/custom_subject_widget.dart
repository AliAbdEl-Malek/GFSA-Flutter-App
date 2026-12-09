import 'package:flutter/material.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/group_logix_subject_model.dart';
import 'package:logix_app/screen/group_logix/widget_group/detail_view_group_logix.dart';
import 'package:logix_app/widget/image_widegt.dart';
import 'package:logix_app/widget/my_widgetHtml.dart';
import 'package:shimmer_animation/shimmer_animation.dart';


class CustomSubjectWidget extends StatelessWidget {
  const CustomSubjectWidget({
    super.key, required this.data,
  });
final DataOfSubject data;
  @override
  Widget build(BuildContext context) {
    return  InkWell(onTap: () {
      Navigator.push(context, MaterialPageRoute(builder: (context) => DetailGroupLogixScreen(data:data),));
    },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal:8.0),
        child: SizedBox(

          child: Card(
            elevation: .1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),

            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(padding: EdgeInsets.symmetric(horizontal: 5.0,vertical: 3),
                  width: 120.0,


                  child: ClipRRect(
                      borderRadius: BorderRadius.circular(10.0),child: ImageWidget(imageUrl: data.image!,)),
                )
                ,

                SizedBox(width: 5,),
                Expanded(child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(data.header.toString(),style: Theme.of(context).textTheme.displayMedium,overflow: TextOverflow.ellipsis,maxLines: 2,),
                        MyWidgetHtmlWithMaxLine(htmlData:data.showDescription.toString(),maxLines: 1,textStyle:Theme.of(context).textTheme.displayMedium ,textOverflow: TextOverflow.ellipsis,),

                        Text(data.createdOn.toString(),style: Theme.of(context).textTheme.headlineMedium?.copyWith(color:kColorsBlackLight,fontSize: 12),),
                      ]
                  ),
                ))
              ],
            ),),
        ),
      ),
    );
  }
}


class ShimmerCustomSubjectWidget extends StatelessWidget {
  const ShimmerCustomSubjectWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 10,
      itemBuilder: (context, index) => Shimmer(
        enabled: true,
        child: Padding(
          padding: const EdgeInsets.all(2.0),
          child: SizedBox(
            width: 120.0,
            height: 90,
            child: Card(


              elevation: .2,
            ),
          ),
        )),);
  }
}
