import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_ticket_controller.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/model/profile_model.dart';
import 'package:logix_app/model/gfsa_ticket.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('gfsa_tickets_test_');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      channel,
      (call) async => tempDir.path,
    );
    await GetStorage.init();
  });

  setUp(() async {
    await stg.erase();
    await storeAuthToken('token');
    Get.reset();
    Get.testMode = true;
  });

  tearDownAll(() async {
    // GetStorage may flush queued writes after a test body completes. Keep the
    // mocked path_provider channel alive for the isolate lifetime.
  });

  test('caches list tickets by login and org', () async {
    var attempts = 0;
    final client = MockClient((request) async {
      attempts++;
      expect(request.url.path, gfsaTicketsListPath);
      return http.Response(
        '''
{
  "result": {
    "items": [
      {
        "ticketNo": "T-1001",
        "subject": "Printer issue",
        "status": "Open"
      }
    ],
    "totalCount": 1
  }
}
''',
        200,
      );
    });
    final profileController = ProfileController()
      ..profile.value = ProfileModel(
        empID: '2314550',
        empCode: '12345',
        branchID: 10041,
      );

    await stg.write(usernameStg, '12345');
    await stg.write(saveId, '12345');
    await stg.write(selectedOrganizationUnitIdStg, 10041);
    await stg.write(selectedOrganizationUnitRootIdStg, 10037);

    final controller = GfsaTicketController(
      client: client,
      profileController: profileController,
    );
    await controller.fetchTickets(refresh: true);

    expect(attempts, 1);
    expect(controller.records, hasLength(1));
    expect(controller.totalCount.value, 1);

    final cachedController = GfsaTicketController(
      client: client,
      profileController: profileController,
    );
    await cachedController.fetchTickets();

    expect(attempts, 1);
    expect(cachedController.records, hasLength(1));
    expect(cachedController.totalCount.value, 1);
  });

  test('caches dashboard tickets by login and org', () async {
    var attempts = 0;
    final client = MockClient((request) async {
      attempts++;
      expect(request.url.path, gfsaTicketsDashboardPath);
      return http.Response(
        '''
{
  "result": [
    {
      "totalCount": 1,
      "items": [
        {
          "ticketNumber": 2001,
          "subject": "Dashboard ticket",
          "statusName": "Open"
        }
      ]
    }
  ]
}
''',
        200,
      );
    });
    final profileController = ProfileController()
      ..profile.value = ProfileModel(
        empID: '2314550',
        empCode: '1102605',
        branchID: 10042,
      );

    await stg.write(usernameStg, '1102605');
    await stg.write(saveId, '1102605');
    await stg.write(selectedOrganizationUnitIdStg, 10042);
    await stg.write(selectedOrganizationUnitRootIdStg, 10037);

    final controller = GfsaTicketController(
      client: client,
      profileController: profileController,
    );
    await controller.fetchDashboard(refresh: true);

    expect(attempts, 1);
    expect(controller.dashboardSections, hasLength(1));

    final cachedController = GfsaTicketController(
      client: client,
      profileController: profileController,
    );
    await cachedController.fetchDashboard();

    expect(attempts, 1);
    expect(cachedController.dashboardSections, hasLength(1));
  });
}
