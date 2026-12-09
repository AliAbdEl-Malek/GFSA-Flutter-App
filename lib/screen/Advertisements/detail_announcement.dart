import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logix_app/screen/Advertisements/announcement_model.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';



class DetailAnnouncement extends StatelessWidget {
  const DetailAnnouncement({Key? key, required this.img, required this.announcementModel, }) : super(key: key);
final String img;
final AnnouncementModel announcementModel;
  @override
  Widget build(BuildContext context) {
    final _scaffoldKey = GlobalKey<ScaffoldState>();
    String languageCode = Localizations.localeOf(context).languageCode;
    return Scaffold(
      drawer: MainDrawer(),
      bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),

      appBar: CusAppBar(context,'Announcements'.tr,),



      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
               // decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
                child: ClipRRect(
                 // borderRadius: BorderRadius.circular(10),
                  child: FadeInImage.assetNetwork(
                    fit: BoxFit.cover,
                    image:img
                    ,
                    imageErrorBuilder: (c, o, s) => Image.asset("assets/placeholder_3x1.png", fit: BoxFit.cover), placeholder: 'assets/placeholder_1x1.png',
                  ),
                ),
              ),
              SizedBox(height: 5,),

              Container(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(announcementModel.subject.toString(),style: Theme.of(context).textTheme.headlineSmall,),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
