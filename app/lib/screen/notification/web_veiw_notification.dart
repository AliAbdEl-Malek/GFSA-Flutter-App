import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:url_launcher/url_launcher.dart';

class WebViewNotification extends StatefulWidget {
  final String url;

  const WebViewNotification({super.key, required this.url});

  @override
  State<WebViewNotification> createState() => _WebViewNotificationState();
}

class _WebViewNotificationState extends State<WebViewNotification> {
  bool _opening = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openExternally());
  }

  Future<void> _openExternally() async {
    final opened = await launchUrl(
      Uri.parse(widget.url),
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
    final scaffoldKey = GlobalKey<ScaffoldState>();
    return Scaffold(
      key: scaffoldKey,
      drawer: MainDrawer(),
      bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home),
      appBar: CusAppBar(context, 'Details'.tr),
      body: SafeArea(
        child: Center(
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
      ),
    );
  }
}
