import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../Constants.dart';
import '../../controller/login_controller.dart';
import '../../router/route_constants.dart';
import 'scanner_error_widget.dart';
import '../../widget/dailog_widget.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeScannerWithScanWindow extends StatefulWidget {
  const BarcodeScannerWithScanWindow({super.key});

  @override
  State<BarcodeScannerWithScanWindow> createState() =>
      _BarcodeScannerWithScanWindowState();
}

class _BarcodeScannerWithScanWindowState
    extends State<BarcodeScannerWithScanWindow> {
  final MobileScannerController controller = MobileScannerController();
  bool _hasHandledScan = false;
  String? _errorMessage;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final List<Barcode> barcodes = capture.barcodes;
    if (_hasHandledScan || barcodes.isEmpty) {
      return;
    }
    final code = barcodes.first.rawValue;
    if (code == null || code.isEmpty) {
      return;
    }
    _hasHandledScan = true;
    _handleCode(code);
  }

  Future<void> _handleCode(String code) async {
    await controller.stop();
    Get.offNamed(memberScreenRoute);

    try {
      final decodedString = utf8.decode(base64.decode(code));
      final jsonObject = json.decode(decodedString) as Map<String, dynamic>;

      final username = jsonObject['USERNAME']?.toString() ?? '0';
      final password = jsonObject['PASSWORD']?.toString() ?? '0';
      final companyMember = jsonObject['CompnyMember']?.toString() ?? '';
      final dateTime = jsonObject['DateTime']?.toString() ?? '';

      final now = DateTime.now();
      final formatter = DateFormat('MM/dd/yyyy, hh:mm:ss a');
      final dateTime1 = formatter.parse(dateTime);
      final dateTimeIn2Minutes = dateTime1.add(const Duration(minutes: 2));
      final timeNow = formatter.parse(formatter.format(now));

      if (dateTimeIn2Minutes.isAfter(timeNow)) {
        Get.put(LoginController()).memberApi(getMemberId: companyMember);
        Get.put(LoginController()).apiLogin(
          userName: username,
          pass: password,
          memberID: companyMember,
        );
      } else {
        GetSnackMsg(
          msg: 'الرجاء اعادة تحديث QR'.tr,
          bgClr: kColorsDanger,
          txClr: kColorsBackground,
        ).showTxt();
      }
    } catch (_) {
      Get.put(LoginController()).apiLogin(
        userName: '0',
        pass: '0',
        memberID: '',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: controller,
            onDetect: _onDetect,
          ),
          if (_errorMessage != null)
            ScannerErrorWidget(message: _errorMessage!),
          Positioned(
            top: 30,
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios,
                  color: Colors.white,
                ),
                onPressed: Get.back,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
