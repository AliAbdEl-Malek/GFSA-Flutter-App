
import 'package:material_ui/material_ui.dart';
import 'package:loading_indicator/loading_indicator.dart';
import '../../../Constants.dart';
import '../../../controller/groupLogix_Controller.dart';

import 'common_q_card_widget.dart';
import 'custom_forum_widget.dart';
import 'notification_logix_widget.dart';
import '../../../widget/appbar.dart';
import '../../../widget/button_navigator_bar.dart';

import 'custom_subject_widget.dart';

import '../../../widget/no_data_widget.dart';


import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';


class CustomViewLogixScreen extends StatelessWidget {
  const CustomViewLogixScreen({Key? key, required this.type, required this.title, }) : super(key: key);
  final int type ;
  final String title ;

  @override
  Widget build(BuildContext context) {
    return
      GetBuilder<GroupLogixController>(
          builder: (con) {
            return Scaffold(
              appBar: CusAppBar(context,title,),
              bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.group,),
              body: Padding(
                padding: const EdgeInsets.all(8.0),
                child:con.isLoading?ShimmerCustomSubjectWidget(): Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: NotificationListener<ScrollNotification>(
                          onNotification: (ScrollNotification scrollInfo) {
                            if (!con.pageLoading && scrollInfo.metrics.pixels ==
                                scrollInfo.metrics.maxScrollExtent&&con.groupLogixSubjectModel.pagination!.hasNextPage!) {
                              con.apiGetGroupLogixSubject(type, con.groupLogixSubjectModel.pagination!.nextPage!);
                              // start loading data
                              print("loading next page");
                              con.onPageLoading(true);
                            }
                            return true;
                          },
                          child:


                          con.dateSubject.isEmpty?NoDataWidget(): ListView.builder(
                            itemCount: con.dateSubject.length,
                            itemBuilder: (context, index)  {

                              if(type==3){
                                return CustomSubjectWidget(data: con.dateSubject[index],);
                              }else if(type==2){

                                return CustomForumWidget(data: con.dateSubject[index],);
                              }
                              else if(type==4){

                                return CustomSubjectWidget(data: con.dateSubject[index],);

                              }
                              else if(type==1){

                                return CommonQuesitionCardWidget(data: con.dateSubject[index], index: index,) ;

                              }  else if(type==5){

                                return NotificationLogixGroupCard(data: con.dateSubject[index],);
                              }
                              return null;
                            }


                          ),
                        )),

                    Container(
                      height: con.pageLoading ? 60.r : 0,
                      color: Colors.transparent,
                      child: Center(
                        child: LoadingIndicator(indicatorType: Indicator.ballGridPulse, colors: [kColorsPrimary],),
                      ),
                    ),
                  ],
                ),
              ),


            );
          }
      )
    ;

  }
}






