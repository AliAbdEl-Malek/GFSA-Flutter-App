import 'package:flutter/material.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/group_logix_subject_model.dart';
import 'package:logix_app/screen/group_logix/widget_group/detail_view_group_logix.dart';
import 'package:logix_app/widget/image_widegt.dart';

class CustomForumWidget extends StatelessWidget {
  const CustomForumWidget({
    super.key, required this.data,
  });
  final DataOfSubject data;
  @override
  Widget build(BuildContext context) {
    return InkWell(onTap: () {
      Navigator.push(context, MaterialPageRoute(builder: (context) => DetailGroupLogixScreen(data: data,),));
    },
      child: Card(
        elevation: .1,

        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(padding: EdgeInsets.symmetric(horizontal: 5.0,vertical: 0),
                    width: 120.0,


                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(10.0),child:ImageWidget(imageUrl: data.image.toString(),)),
                  )
                  ,
                  SizedBox(width: 5,),

                  Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(data.header.toString(),style: Theme.of(context).textTheme.displayMedium,),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal:8.0),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("بواسطة: "+data.userFullName.toString(),style: Theme.of(context).textTheme.headlineMedium?.copyWith(color:kColorsBlack.withOpacity(.6),fontSize: 10),),
                                  Text(data.createdOn.toString(),style: Theme.of(context).textTheme.headlineMedium?.copyWith(color:kColorsBlackLight,fontSize: 10),),



                                ],
                              ),
                              Row(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Image.asset("icons/messages.png",width: 20,height: 20,color: kColorsPrimary,),
                                  ),

                                  Text(" تعليقات"+ " "+data.countComment.toString()+"",style: Theme.of(context).textTheme.headlineMedium?.copyWith(color:kColorsBlackLight,fontSize: 10),),

                                ],
                              ),
                            ],
                          ),
                        ),



                      ]
                  ))
                ],
              ),

            ],
          ),
        ),),
    );
  }
}