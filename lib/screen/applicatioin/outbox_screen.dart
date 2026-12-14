import 'package:material_ui/material_ui.dart';
import 'package:loading_indicator/loading_indicator.dart';
import '../../controller/outbox_controller.dart';
import '../../controller/transaction_controller.dart';
import 'group_widget/application_card_custom.dart';
import '../../widget/appbar.dart';
import '../../widget/button_navigator_bar.dart';
import '../../widget/no_data_widget.dart';

import '../../Constants.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class OutBoxScreen extends StatelessWidget {
  final TransactionController _transactionController=Get.put(TransactionController());


  final OutboxController controller=Get.put(OutboxController());

  @override
  Widget build(BuildContext context) {
    return  Obx(() =>
        Scaffold(
          appBar: CusAppBar(context, 'Outbox'.tr,),
          bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),
          body:!controller.startLoading.value? Column(
            children: [
              Expanded(
                  child: NotificationListener<ScrollNotification>(
                      onNotification: (ScrollNotification scrollInfo) {
                        if (!controller.isLoading.value && scrollInfo.metrics.pixels ==
                            scrollInfo.metrics.maxScrollExtent) {
                          controller.apiGetOutbox();
                          // start loading data
                          controller.onLoading(true);
                        }
                        return true;
                      },
                      child:controller.outboxList.value.isEmpty?NoDataWidget(): ListView.builder(itemCount: controller.outboxList.value.length,itemBuilder: (context, index) => ApplicationCardCustom(applicationModel:  controller.outboxList.value[index]),))),

              Container(
                height: controller.isLoading.value ? 60.r : 0,
                color: Colors.transparent,
                child: Center(
                  child: LoadingIndicator(indicatorType: Indicator.ballGridPulse, colors: [kColorsPrimary],),
                ),
              ),
            ],
          ):ApplicationCardCustomShimmer(),
        ),
    );

  }
}




