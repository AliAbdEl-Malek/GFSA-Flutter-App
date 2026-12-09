


import 'package:flutter/material.dart';
import 'package:logix_app/model/group_logix_subject_model.dart';
import 'package:logix_app/widget/image_widegt.dart';

class NotificationLogixGroupCard extends StatelessWidget {
  const NotificationLogixGroupCard({
    super.key, required this.data,
  });
  final DataOfSubject data;
  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.all(0.0),
        child:   SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(

                  children: [

                    Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                              borderRadius: BorderRadius.circular(10.0),child: SizedBox(
                              height: 150,
                              width: double.infinity,
                              child: ImageWidget(imageUrl: data.image.toString(),))),

                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(data.createdOn.toString(),style: Theme.of(context).textTheme.displayMedium,),
                          ),
                        ],
                      ),
                    ),
                  ]
              ),
            )));
  }
}