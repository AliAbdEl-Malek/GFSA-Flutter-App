import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/new_request_controller.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:url_launcher/url_launcher.dart';

class WebViewRequest extends StatefulWidget {
  final String url;

  const WebViewRequest({Key? key, required this.url}) : super(key: key);

  @override
  State<WebViewRequest> createState() => _WebViewRequestState();
}

class _WebViewRequestState extends State<WebViewRequest> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final NewRequestFormController _newRequestFormController =
      Get.put(NewRequestFormController());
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
    final languageCode = Localizations.localeOf(context).languageCode;
    return Scaffold(
      key: _scaffoldKey,
      drawer: MainDrawer(),
      bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.request),
      appBar: CusAppBar(
        context,
        languageCode == Arabic
            ? _newRequestFormController.name.toString()
            : _newRequestFormController.name2.toString(),
      ),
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
