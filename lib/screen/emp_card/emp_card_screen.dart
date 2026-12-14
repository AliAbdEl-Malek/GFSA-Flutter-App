import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../Constants.dart';
import '../../controller/emp_card_controller.dart';
import '../../widget/appbar.dart';
import '../../widget/button_navigator_bar.dart';
import '../../widget/circular_progress.dart';

class EmpCardScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => EmpCartScreenState();
}

class EmpCartScreenState extends State<EmpCardScreen> {
  final empCardController = Get.put(EmpCardController());
  String getLogoUrl() {
    var logoUrl = (stg.read(urlApiFacilityLogo) != null)
        ? stg.read(urlApiFacilityLogo)
        : "";
    logoUrl = GetStorage().read(erpUrl).toString() + logoUrl;
    return logoUrl;
  }

  @override
  void initState() {
    super.initState();
    Get.put(EmpCardController()).apiGetEmpCardData();
  }

  @override
  Widget build(BuildContext context) {
    final _scaffoldKey = GlobalKey<ScaffoldState>();
    bool languageCode = Localizations.localeOf(context).languageCode == "ar";
    return Scaffold(
        key: _scaffoldKey,
        bottomNavigationBar:
            CustomBottomNavBar(selectedMenu: MenuState.request),
        appBar: CusAppBar(context, "بطاقة الموظف"),
        body: Obx(
          () => empCardController.loading.value
              ? CircularProgress()
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 0.9.sw,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: Container(
                                  width: 0.9.sw,
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF178CAF),
                                        Color(0xFF55C2D8),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      stops: [0.0, 1.0],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.white.withOpacity(0.06),
                                          Colors.white.withOpacity(0.0),
                                        ],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: SizedBox(
                                      height: 120.h,
                                      width: double.infinity,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          CircleAvatar(
                                              backgroundColor:
                                                  kColorsBackground,
                                              radius: 30,
                                              child: empCardController
                                                          .empCardModel
                                                          .value
                                                          .empPhotoPath !=
                                                      ''
                                                  ? CircleAvatar(
                                                      radius: 28,
                                                      backgroundImage:
                                                          NetworkImage(
                                                        GetStorage()
                                                                .read(erpUrl)
                                                                .toString() +
                                                            empCardController
                                                                .empCardModel
                                                                .value
                                                                .empPhotoPath!
                                                                .substring(1),
                                                      ),
                                                      backgroundColor:
                                                          kColorsBackground,
                                                    )
                                                  : CircleAvatar(
                                                      radius: 28,
                                                      backgroundColor:
                                                          kColorsBackground,
                                                      child: Icon(Icons.person,
                                                          color: kColorsPrimary,
                                                          size: 15))),
                                          Image(
                                            image: NetworkImage(getLogoUrl()),
                                          ),
                                          // Image.asset("assets/logix.png",height: 60, width: 200.w),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Align(
                                      alignment: Alignment.centerRight,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8.0, vertical: 2),
                                        child: Text(
                                          languageCode
                                              ? empCardController.empCardModel
                                                      .value.empNameAr ??
                                                  ""
                                              : empCardController.empCardModel
                                                      .value.empNameEn ??
                                                  "",
                                          style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w900),
                                        ),
                                      )),
                                  Align(
                                      alignment: Alignment.centerRight,
                                      child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8.0, vertical: 2),
                                          child: Text(
                                              languageCode
                                                  ? empCardController
                                                          .empCardModel
                                                          .value
                                                          .empJobTitle ??
                                                      ""
                                                  : empCardController
                                                          .empCardModel
                                                          .value
                                                          .empJobTitleEn ??
                                                      "",
                                              style: TextStyle(fontSize: 12)))),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  Align(
                                      alignment: Alignment.centerRight,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8.0, vertical: 8),
                                        child: const Divider(
                                          color: Colors.white70,
                                          thickness: 1,
                                          height: 1,
                                        ),
                                      )),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Row(
                                              children: [
                                                Icon(Icons.badge_outlined,
                                                    size: 22,
                                                    color: Colors.white),
                                                SizedBox(
                                                  width: 5,
                                                ),
                                                Text("رقم الموظف",
                                                    style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w900))
                                              ],
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8.0, horizontal: 24),
                                            child: Row(
                                              children: [
                                                Icon(
                                                    Icons
                                                        .perm_identity_outlined,
                                                    size: 22,
                                                    color: Colors.white),
                                                SizedBox(
                                                  width: 5,
                                                ),
                                                Text("رقم الهوية",
                                                    style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w900))
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8.0),
                                            child: Row(
                                              children: [
                                                Text(
                                                    empCardController
                                                            .empCardModel
                                                            .value
                                                            .empCode ??
                                                        "--",
                                                    style:
                                                        TextStyle(fontSize: 14))
                                              ],
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 24),
                                            child: Row(
                                              children: [
                                                Text(
                                                    empCardController
                                                            .empCardModel
                                                            .value
                                                            .empIDNo ??
                                                        "--",
                                                    style:
                                                        TextStyle(fontSize: 14))
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Row(
                                              children: [
                                                Icon(Icons.mail_outline,
                                                    size: 20,
                                                    color: Colors.white),
                                                SizedBox(
                                                  width: 5,
                                                ),
                                                Text("البريد الإلكتروني",
                                                    style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w900))
                                              ],
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8.0, horizontal: 24),
                                            child: Row(
                                              children: [
                                                Icon(
                                                    Icons.phone_iphone_outlined,
                                                    size: 20,
                                                    color: Colors.white),
                                                SizedBox(
                                                  width: 5,
                                                ),
                                                Text("رقم الهاتف",
                                                    style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w900))
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8.0),
                                            child: Row(
                                              children: [
                                                Text(
                                                    empCardController
                                                            .empCardModel
                                                            .value
                                                            .empEmail ??
                                                        "--",
                                                    style:
                                                        TextStyle(fontSize: 12))
                                              ],
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 24),
                                            child: Row(
                                              children: [
                                                Text(
                                                  empCardController.empCardModel
                                                          .value.empMobileNo ??
                                                      "--",
                                                  style:
                                                      TextStyle(fontSize: 12),
                                                  textDirection:
                                                      TextDirection.ltr,
                                                )
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 18.h),
                                ],
                              ),
                            ],
                          ),
                        ),
                      )
                    ],
                  )),
        ));
  }
}
