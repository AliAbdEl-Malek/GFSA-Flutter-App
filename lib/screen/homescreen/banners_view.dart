import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/screen/Advertisements/announcement_controllar.dart';
import 'package:logix_app/screen/Advertisements/detail_announcement.dart';


import 'package:shimmer_animation/shimmer_animation.dart';
class BannersView extends GetWidget<AnnouncementController> {


  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GetBuilder<AnnouncementController>(

          builder: (con) {

            double _width =  con.announceList != null ? (con.announceList!.length != 0 ?MediaQuery.of(context).size.width:0):MediaQuery.of(context).size.width;
            return Container(
              width: _width,
              height: _width * 0.45,
              child: con.announceList != null ? con.announceList!.length != 0 ? Stack(
                fit: StackFit.expand,
                children: [
                  CarouselSlider.builder(
                    options: CarouselOptions(
                      viewportFraction: 1,
                      autoPlay: true,
                      enlargeCenterPage: true,
                      disableCenter: true,
                      onPageChanged: (index, reason) {
                       con.setCurrentIndex(index);
                      },
                    ),
                    itemCount: con.announceList!.length == 0 ? 1 : con.announceList!.length,
                    itemBuilder: (context, index, _) {

                      return InkWell(
                        onTap: () {
                           Get.to(DetailAnnouncement(announcementModel: con.announceList![index],img: GetStorage().read(erpUrl).toString()+ '${con.announceList![index].attachFile!.replaceAll('~/','')}',));
                        },
                        child: Container(
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: FadeInImage.assetNetwork(
                               fit: BoxFit.cover,

                              image:stg.read(erpUrl).toString()+ '${con.announceList![index].attachFile!.replaceAll('~/','')}'
                                  ,
                              imageErrorBuilder: (c, o, s) => Image.asset("assets/placeholder_3x1.png", fit: BoxFit.cover), placeholder: 'assets/placeholder_1x1.png',
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  Positioned(
                    bottom: 5,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: con.announceList!.map((banner) {
                        int index = con.announceList!.indexOf(banner);
                        return TabPageSelectorIndicator(
                          backgroundColor: index == con.currentIndex ? Theme.of(context).primaryColor : Colors.grey,
                          borderColor: index == con.currentIndex ? Theme.of(context).primaryColor : Colors.grey,
                          size: 10,


                        );
                      }).toList(),
                    ),
                  ),
                ],
              ) : Center(child: Text('No banner available')) : Shimmer(
                duration: Duration(seconds: 2),
                enabled: con.announceList == null,
                child: Container(margin: EdgeInsets.symmetric(horizontal: 10), decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),

                )),
              ),
            );
          },
        ),

        SizedBox(height: 5),
      ],
    );
  }


}

