import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../Constants.dart';

import 'package:logix_app/widget/appbar.dart';

class OurTeam extends StatefulWidget {
  @override
  _OurTeamState createState() => _OurTeamState();
}

class _OurTeamState extends State<OurTeam> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:  AppBar(

        backgroundColor: kColorsBackground,
        title: Text( 'Our Team'.tr,
          style: Theme
              .of( context )
              .textTheme
              .displayLarge!.copyWith(color: Colors.black87), )
        ,
        centerTitle: true,
        leading: const GfsaBackButton(color: Colors.black87),
      ),
      body: Column(
        children: [
          SizedBox( height:20.h),
          Expanded(child: ListView.builder(
            itemCount: 2,
            itemBuilder: (context, index) =>  Container(

              alignment: Alignment.centerLeft,
                 margin: EdgeInsets.symmetric(horizontal: 10.r,vertical: 15.r),
             height: 100.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.r),
                  color: kColorsBackground,
                  boxShadow: [
                    BoxShadow(
                        color: Colors.grey[300]!,
                        offset: Offset(0,1),
                        blurRadius: 5,

                    ),
                  ]
              ),
              child:Padding(
                padding:  EdgeInsets.symmetric(horizontal:10.0.r),
                child: Row(

                  children: [
                  CircleAvatar(

                  radius:30.h,
                  backgroundImage:NetworkImage( 'https://lh3.googleusercontent.com/proxy/VlOYtRvcmxtD1IBDJt1pF8JgyrTUYW7IOGYI8P1g-K5-gP83EYwjyGxgAOvAxMemvu69xChGefDGAXQTztiyPaSRpktg2Q',),
                ),
                    SizedBox(width: 20.w,),
                    Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('Fawaz Qasem',style: Theme.of(context).textTheme.displayLarge!.copyWith(color: Colors.black),),
                Text('mobile Developer',style: Theme.of(context).textTheme.displaySmall),

            ],)

                  ],
                ),
              ),

            ),

          ) )
        ],
      ),
    );
  }
}

