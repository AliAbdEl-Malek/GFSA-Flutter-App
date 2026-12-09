import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/login_controller.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/screen/member/scanner_error_widget.dart';
import 'package:logix_app/widget/dailog_widget.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';

class BarcodeScannerWithScanWindow extends StatefulWidget {
  const BarcodeScannerWithScanWindow({Key? key}) : super(key: key);

  @override
  State<BarcodeScannerWithScanWindow> createState() =>
      _BarcodeScannerWithScanWindowState();
}

class _BarcodeScannerWithScanWindowState
    extends State<BarcodeScannerWithScanWindow> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? _controller;
  bool _hasHandledScan = false;
  String? _errorMessage;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _onQRViewCreated(QRViewController controller) {
    _controller = controller;
    controller.scannedDataStream.listen((scanData) {
      if (_hasHandledScan) {
        return;
      }
      final code = scanData.code;
      if (code == null || code.isEmpty) {
        return;
      }
      _hasHandledScan = true;
      _handleCode(code);
    });
  }

  Future<void> _handleCode(String code) async {
    await _controller?.pauseCamera();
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
          QRView(
            key: qrKey,
            onQRViewCreated: _onQRViewCreated,
            onPermissionSet: (controller, permission) {
              if (!permission && mounted) {
                setState(() {
                  _errorMessage = 'Camera permission denied';
                });
              }
            },
            overlay: QrScannerOverlayShape(
              borderColor: Colors.white,
              borderRadius: 10,
              borderLength: 20,
              borderWidth: 5,
              cutOutSize: 250,
            ),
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
