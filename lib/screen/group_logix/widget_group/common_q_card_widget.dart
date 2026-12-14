import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../Constants.dart';
import '../../../controller/groupLogix_Controller.dart';
import '../../../model/group_logix_subject_model.dart';
import '../../../widget/my_widgetHtml.dart';


class CommonQuesitionCardWidget extends StatelessWidget {
  const CommonQuesitionCardWidget({super.key, required this.data, required this.index});
  final  DataOfSubject data;
  final  int index;
  @override
  Widget build(BuildContext context) {
    return    GetBuilder<GroupLogixController>(
        builder: (con) {
          return Card(
            color: data.show ? kColorsPrimaryLight : kColorsBackground,
            child: ExpansionTile(
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              expandedAlignment:Alignment.topRight ,


              onExpansionChanged: (value) {
                con.onClickOpen(data);
              },


              trailing: FaIcon(data.show ? FontAwesomeIcons.xmark : FontAwesomeIcons.plus, color: kColorsBlack,),

              title: Container(

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text((index+1).toString().padLeft(2, '0'),style: Theme.of(context).textTheme.titleLarge!.copyWith(color: kColorsBlackLight2,fontSize: 25,fontWeight: FontWeight.w900),),
                    Text(data.header.toString(),style: Theme.of(context).textTheme.displayMedium!.copyWith(color: kColorsBlack,fontSize: 14),),
                  ],
                ),
              ),
              children: [

                Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: MyWidgetHtml(htmlData:data.showDescription.toString(),),
                ),
              ],
            ),
          );
        }
    );
  }
}