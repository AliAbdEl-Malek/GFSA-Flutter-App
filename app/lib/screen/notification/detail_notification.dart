import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/notification_controller.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/cutom_appbar.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailNotificationScreen extends StatefulWidget {
  @override
  _DetailNotificationScreenState createState() => _DetailNotificationScreenState();
}

class _DetailNotificationScreenState extends State<DetailNotificationScreen> {
  bool _opening = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openExternally());
  }

  Future<void> _openExternally() async {
    final target = Uri.parse(
      '${GetStorage().read(erpUrl)}${Get.find<NotificationController>().url!.substring(1)}',
    );
    final opened = await launchUrl(
      target,
      mode: LaunchMode.externalApplication,
    );
    if (!mounted) {
      return;
    }
    if (opened) {
      Get.back();
      return;
    }
    setState(() {
      _opening = false;
      _errorMessage = 'Could not open the linked page.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final _scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: _scaffoldKey,
      drawer: MainDrawer(),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(95.r),
        child: Builder(
          builder: (context) => MyAppBar(
            title: 'Details'.tr,
            scaffoldState: _scaffoldKey,
          ),
        ),
      ),
      body: Center(
        child: _opening
            ? const CircularProgress()
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _errorMessage ?? '',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _openExternally,
                      child: const Text('Open again'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
