import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:logix_app/Constants.dart';
import 'package:logix_app/screen/definition_Salary/generate_token_model.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../widget/dailog_widget.dart';

class PdfViewerPage extends StatefulWidget {
  final int sendTo;
  final int sample;
  final GenerateTokenModel generateTokenModel;

  const PdfViewerPage({super.key, required this.sendTo, required this.sample, required this.generateTokenModel});
  @override
  _PdfViewerPageState createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<PdfViewerPage> {
  File? pdfFile;
  bool isLoading = false;
  Uint8List? bytes;
  late final String url =
      '${GetStorage().read(erpUrl)}/Apps/Workflow/Reports/Definition_Salary?token=${widget.generateTokenModel.token.toString()}&USER_ID=${widget.generateTokenModel.useRID.toString()}&Send_TO=${widget.sendTo}&Sample=${widget.sample}';

  Future<void> loadNetwork() async {
    setState(() {
      isLoading = true;
    });
    print(url);
    try {
      try {
        final response = await http.get(Uri.parse(url));
        print("Redirect: ${response.isRedirect}, Location: ${response.headers['location']}");
        print("Response status: ${response.statusCode}");
        print("Content-Type: ${response.headers['content-type']}");
        print("PDF size: ${response.bodyBytes.length}");
        if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
          bytes = response.bodyBytes;
        } else {
          GetSnackMsg(msg: 'Failed to download PDF.', bgClr: kColorsDanger, txClr: kColorsBackground).showTxt();
          return;
        }
      } catch (e) {
        GetSnackMsg(
          msg: 'Error accessing report.',
          bgClr: kColorsDanger,
          txClr: kColorsBackground,
        ).showTxt();
        return;
      }
      final filename = "SalaryDefinition.pdf";
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$filename');
      print("filePath: ${file.path}");
      final data = bytes;
      if (data == null) {
        GetSnackMsg(
                msg: 'Error displaying report.',
                bgClr: kColorsDanger,
                txClr: kColorsBackground)
            .showTxt();
        return;
      }
      await file.writeAsBytes(data, flush: true);
      if (!mounted) {
        return;
      }
      setState(() {
        pdfFile = file;
        isLoading = false;
      });
    } catch (e) {
      GetSnackMsg(
              msg: 'Error reading report.',
              bgClr: kColorsDanger,
              txClr: kColorsBackground)
          .showTxt();
    } finally {
      if (mounted && isLoading && pdfFile == null) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _openExternally() async {
    final file = pdfFile;
    if (file == null || !file.existsSync()) {
      GetSnackMsg(
        msg: 'File not found.',
        bgClr: kColorsDanger,
        txClr: kColorsBackground,
      ).showTxt();
      return;
    }

    final uri = Uri.file(file.path);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) {
      GetSnackMsg(
        msg: 'Could not open report externally.',
        bgClr: kColorsDanger,
        txClr: kColorsBackground,
      ).showTxt();
    }
  }

  @override
  void initState() {
    super.initState();
    loadNetwork();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(" "),
        actions: [
          Platform.isIOS
              ? const SizedBox()
              : IconButton(
                  onPressed: bytes == null
                      ? null
                      : () async {
                          await Printing.layoutPdf(
                            onLayout: (PdfPageFormat format) async => bytes!,
                          );
                        },
                  icon: const Icon(Icons.print),
                ),
          IconButton(
            onPressed: bytes == null
                ? null
                : () async {
                    Printing.sharePdf(
                      bytes: bytes!,
                      filename: 'definition_salary.pdf',
                    );
                  },
            icon: const Icon(Icons.share),
          ),
          IconButton(
            onPressed: _openExternally,
            icon: const Icon(Icons.open_in_new_rounded),
          ),
        ],
      ),
      body: isLoading
          ? const CircularProgress()
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.picture_as_pdf_rounded, size: 72),
                    const SizedBox(height: 16),
                    Text(
                      'PDF preview removed to reduce app size.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      basename(url),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _openExternally,
                      icon: const Icon(Icons.open_in_new_rounded),
                      label: const Text('Open report'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
