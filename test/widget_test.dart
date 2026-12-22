import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:makc/Model/dc_model.dart';
import 'package:makc/Model/project_model.dart';
import 'package:makc/Screens/dc_page.dart';
import 'package:makc/Screens/login_page.dart';
import 'package:makc/Screens/new_dashboard_page.dart';
import 'package:makc/Utils/role_router.dart';
import 'package:makc/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
  });

  final pendingSampleJson = {
    'data': [
      {
        'id': 17,
        'year': '2026-27',
        'quotation_date': '2026-12-10',
        'quotation_no': '3',
        'quotation_ref': 'PRO/2026-27/3',
        'quotation_date_rev': '2026-12-12',
        'quotation_validity_date': null,
        'price_validity_date': null,
        'quotation_ref_rev': 'PRO/2026-27/3.F',
        'quotation_finish_work_date': null,
        'quotation_prepared_id': 9,
        'prepared_name': 'Mr. Vinod Kumar K',
        'prepared_email': 'vinodmakcautomations@gmail.com',
        'prepared_mobile': '7338504441',
        'quotation_sales_id': 28,
        'sales_name': 'field team 1',
        'sales_email': 'field1@gmail.com',
        'sales_mobile': '9999999964',
        'project_start_date': null,
        'quotation_credentials': null,
        'quotation_buyer_id': 46,
        'buyer_name': 'Test lead 1',
        'quotation_property_id': 4,
        'property_name': 'Independent House',
        'quotation_category_id': '5,3,7,1,2,4,6',
        'quotation_category_name':
            'BLE, Brass, Common, Frame, Frameless, IP, Wireless',
        'quotation_service_id': '12,3,2,9,10,7,6,5,1,4',
        'quotation_service_name':
            'Audio, Curtain/Blind Automation, Door Automation, Gate Automation, HVAC, Lighting, Networking, Security, Smart Switches/Electrical Automation, Surveillance',
        'quotation_amount': '303410.00',
        'quotation_status': 'Ongoing',
      },
    ],
  };

  final completedSampleJson = {
    'data': [
      {
        'id': 9,
        'year': '2026-27',
        'quotation_date': '2026-11-23',
        'quotation_no': '1',
        'quotation_ref': 'PRO/2026-27/1',
        'quotation_date_rev': '2026-10-22',
        'quotation_validity_date': null,
        'price_validity_date': null,
        'quotation_ref_rev': 'PRO/2026-27/1',
        'quotation_finish_work_date': null,
        'quotation_prepared_id': 9,
        'prepared_name': 'Mr. Vinod Kumar K',
        'prepared_email': 'vinodmakcautomations@gmail.com',
        'prepared_mobile': '7338504441',
        'quotation_sales_id': 28,
        'sales_name': 'field team 1',
        'sales_email': 'field1@gmail.com',
        'sales_mobile': '9999999964',
        'project_start_date': null,
        'quotation_credentials': null,
        'quotation_buyer_id': 13,
        'buyer_name': 'Guna Shekar',
        'quotation_property_id': 4,
        'property_name': 'Independent House',
        'quotation_category_id': '5,7,2,4',
        'quotation_category_name': 'BLE, Common, Frameless, IP',
        'quotation_service_id': '12,3,2,9,10,7,6,5,1,11,4',
        'quotation_service_name':
            'Audio, Curtain/Blind Automation, Door Automation, Gate Automation, HVAC, Lighting, Networking, Security, Smart Switches/Electrical Automation, Stair Case Light, Surveillance',
        'quotation_amount': '879376.00',
        'quotation_status': 'Complete',
      },
    ],
  };

  final revProject9Json = {
    'data': {
      'id': 9,
      'year': '2026-27',
      'quotation_date': '2026-11-23',
      'quotation_no': '1',
      'quotation_ref': 'PRO/2026-27/1',
      'quotation_date_rev': '2026-10-22',
      'quotation_validity_date': null,
      'price_validity_date': null,
      'quotation_ref_rev': 'PRO/2026-27/1',
      'quotation_finish_work_date': null,
      'quotation_prepared_id': 9,
      'prepared_name': 'Mr. Vinod Kumar K',
      'prepared_email': 'vinodmakcautomations@gmail.com',
      'prepared_mobile': '7338504441',
      'quotation_sales_id': 28,
      'sales_name': 'field team 1',
      'sales_email': 'field1@gmail.com',
      'sales_mobile': '9999999964',
      'project_start_date': null,
      'quotation_credentials': null,
      'quotation_buyer_id': 13,
      'buyer_name': 'Guna Shekar',
      'quotation_property_id': 4,
      'property_name': 'Independent House',
      'quotation_category_id': '5,7,2,4',
      'quotation_category_name': 'BLE, Common, Frameless, IP',
      'quotation_service_id': '12,3,2,9,10,7,6,5,1,11,4',
      'quotation_service_name':
          'Audio, Curtain/Blind Automation, Door Automation, Gate Automation, HVAC, Lighting, Networking, Security, Smart Switches/Electrical Automation, Stair Case Light, Surveillance',
      'quotation_discount_amount': '0.00',
      'quotation_consultancy_design': '45029.00',
      'quotation_installation_amount': '90059.00',
      'quotation_booing_confirmation': '30',
      'quotation_hardware': '60',
      'quotation_installation': '10',
      'quotation_amount': '879376.00',
      'quotation_status': 'Complete',
      'quotation_remarks': 'Priority site handover',
      'subs': [
        {
          'id': 45,
          'quotation_sub_sort': 1,
          'quotation_sub_service_id': 1,
          'sub_service_name': 'Smart Switches/Electrical Automation',
          'quotation_sub_floor_id': 3,
          'floor_name': 'Ground Floor',
          'quotation_sub_area_id': 12,
          'area_name': 'Common',
          'quotation_sub_product_id': 1,
          'product_name': 'Bridge',
          'product_module': null,
          'product_image': null,
          'quotation_sub_price': '14200.00',
          'quotation_sub_quantity': '1',
          'quotation_sub_amount': '14200.00',
          'quotation_sub_notes': null,
          'quotation_sub_isInstalled': null,
          'quotation_sub_status': 'Complete',
        },
        {
          'id': 54,
          'quotation_sub_sort': 10,
          'quotation_sub_service_id': 1,
          'sub_service_name': 'Smart Switches/Electrical Automation',
          'quotation_sub_floor_id': 2,
          'floor_name': 'First Floor',
          'quotation_sub_area_id': 14,
          'area_name': 'Stairs',
          'quotation_sub_product_id': 33,
          'product_name': '1 Socket, 4 Control',
          'product_module': '4M',
          'product_image': 'panel_4m.png',
          'quotation_sub_price': '10043.00',
          'quotation_sub_quantity': '1',
          'quotation_sub_amount': '10043.00',
          'quotation_sub_notes': 'Passage+Stairs',
          'quotation_sub_isInstalled': 1,
          'quotation_sub_status': 'Complete',
        },
      ],
    },
    'image_url': [
      {
        'image_for': 'No Image',
        'image_url':
            'https://makcautomations.com/crmapi/public/assets/images/no_image.jpg',
      },
      {
        'image_for': 'Product',
        'image_url':
            'https://makcautomations.com/crmapi/public/assets/images/product_images/',
      },
    ],
  };

  test('ProjectModel parses real fetchOnGoingProject & fetchCompleteProject JSON',
      () {
    final ongoing = ProjectModel.fromJson(
      (pendingSampleJson['data'] as List).first as Map<String, dynamic>,
    );
    expect(ongoing.id, 17);
    expect(ongoing.displayRef, 'PRO/2026-27/3.F');
    expect(ongoing.buyerName, 'Test lead 1');
    expect(ongoing.serviceNames, hasLength(10));
    expect(ongoing.categoryNames, hasLength(7));
    expect(ongoing.isCompleted, isFalse);

    final completed = ProjectModel.fromJson(
      (completedSampleJson['data'] as List).first as Map<String, dynamic>,
    );
    expect(completed.id, 9);
    expect(completed.buyerName, 'Guna Shekar');
    expect(completed.serviceNames, hasLength(11));
    expect(completed.isCompleted, isTrue);
  });

  test('ProjectDetailModel parses rev-project response with subs and image URLs',
      () {
    final detail = ProjectDetailModel.fromResponse(revProject9Json);
    expect(detail.project.id, 9);
    expect(detail.quotationConsultancyDesign, '45029.00');
    expect(detail.quotationInstallationAmount, '90059.00');
    expect(detail.quotationBookingConfirmation, '30');
    expect(detail.quotationHardware, '60');
    expect(detail.quotationInstallation, '10');
    expect(detail.quotationRemarks, 'Priority site handover');
    expect(detail.subs, hasLength(2));
    expect(detail.floorNames, ['Ground Floor', 'First Floor']);
    expect(
      detail.resolveProductImageUrl(detail.subs.first.productImage),
      'https://makcautomations.com/crmapi/public/assets/images/no_image.jpg',
    );
    expect(
      detail.resolveProductImageUrl(detail.subs.last.productImage),
      'https://makcautomations.com/crmapi/public/assets/images/product_images/panel_4m.png',
    );
    expect(detail.subs.first.isInstalled, isFalse);
    expect(detail.subs.last.isInstalled, isTrue);
  });

  test('RoleRouter allows only user_type 5 (NewDashboardPage) and rejects all others',
      () {
    expect(
      RoleRouter.extractUserType({
        'code': 200,
        'message': 'You have successfully logged in.',
        'data': {
          'token': 'jwt-token',
          'user': {
            'id': 28,
            'name': 'field team 1',
            'mobile': '9999999964',
            'user_type': 5,
            'user_position': 'Sales',
          },
        },
        'raw': {
          'code': 200,
          'data': {
            'token': 'jwt-token',
            'user': {'id': 28, 'mobile': '9999999964', 'user_type': 5},
          },
        },
      }),
      5,
    );
    expect(RoleRouter.screenForUserType(5), isA<NewDashboardPage>());
    expect(RoleRouter.screenForUserType(1), isNull);
    expect(RoleRouter.screenForUserType(3), isNull);
    expect(RoleRouter.screenForUserType(null), isNull);
  });

  testWidgets(
      'NewDashboardPage Pending has Credentials + Details; Completed opens dynamic rev-project details',
      (WidgetTester tester) async {
    var pendingRaw = Map<String, dynamic>.from(
      (pendingSampleJson['data'] as List).first as Map<String, dynamic>,
    );
    final completedList = (completedSampleJson['data'] as List)
        .map((e) => ProjectModel.fromJson(e as Map<String, dynamic>))
        .toList();

    int? updatedProjectId;
    String? updatedCredText;
    int? installedProjectId;
    List<Map<String, int>>? installedPayload;
    final requestedDetailIds = <int>[];
    final pendingSubs = <Map<String, dynamic>>[
      {
        'id': 99,
        'quotation_sub_sort': 1,
        'sub_service_name': 'Lighting',
        'floor_name': 'Ground Floor',
        'area_name': 'Living Room',
        'product_name': 'Dimmer Module',
        'quotation_sub_price': '8000.00',
        'quotation_sub_quantity': '2',
        'quotation_sub_amount': '16000.00',
        'quotation_sub_isInstalled': null,
        'quotation_sub_status': 'Ongoing',
      },
      {
        'id': 100,
        'quotation_sub_sort': 2,
        'sub_service_name': 'Gate Automation',
        'floor_name': 'Common',
        'area_name': 'Common',
        'product_name': 'Gate Sensor',
        'quotation_sub_price': '4500.00',
        'quotation_sub_quantity': '1',
        'quotation_sub_amount': '4500.00',
        'quotation_sub_isInstalled': 1,
        'quotation_sub_status': 'Ongoing',
      },
    ];

    await tester.pumpWidget(
      GetMaterialApp(
        home: NewDashboardPage(
          fetchProfile: (_) async => {
            'code': 200,
            'data': {'name': 'Field Lead'},
          },
          fetchOngoing: (_) async => {
            'code': 200,
            'data': [ProjectModel.fromJson(pendingRaw)],
          },
          fetchCompleted: (_) async => {'code': 200, 'data': completedList},
          updateCredentials: (projectId, creds, token) async {
            updatedProjectId = projectId;
            updatedCredText = creds;
            pendingRaw['quotation_credentials'] = creds;
            return {'code': 200, 'message': 'Updated'};
          },
          updateInstalled: (projectId, installedData, token) async {
            installedProjectId = projectId;
            installedPayload = installedData;
            for (final entry in installedData) {
              for (final sub in pendingSubs) {
                if (sub['id'] == entry['id']) {
                  sub['quotation_sub_isInstalled'] =
                      entry['quotation_sub_isInstalled'];
                }
              }
            }
            return {'code': 200, 'message': 'Installed updated'};
          },
          fetchDetail: (projectId, token) async {
            requestedDetailIds.add(projectId);
            if (projectId == 17) {
              return {
                'code': 200,
                'data': ProjectDetailModel.fromResponse({
                  'data': {
                    ...pendingRaw,
                    'subs': pendingSubs,
                  },
                  'image_url': [],
                }),
              };
            }
            return {
              'code': 200,
              'data': ProjectDetailModel.fromResponse(revProject9Json),
            };
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Field Lead'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('DC'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Test lead 1'), findsOneWidget);
    expect(find.text('field team 1'), findsNothing);
    expect(find.text('PRO/2026-27/3.F'), findsOneWidget);
    expect(find.text('2026-12-12'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('PRO/2026-27/3.F')).dx >
          tester.getTopLeft(find.text('Test lead 1')).dx,
      isTrue,
    );
    expect(
      tester.getTopLeft(find.text('PRO/2026-27/3.F')).dy <
          tester.getTopLeft(find.text('2026-12-12')).dy,
      isTrue,
    );
    expect(find.text('2026-27'), findsNothing);
    expect(find.text('Ongoing'), findsNothing);
    expect(find.text('Amount'), findsNothing);
    expect(find.text('₹3,03,410.00'), findsNothing);

    // Pending card shows Credentials, Progress button, and task pie progress (no Installed or Details button)
    expect(find.text('Credentials'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('Installed'), findsNothing);
    expect(find.text('Details'), findsNothing);

    // Open Credentials popup and update
    await tester.tap(find.text('Credentials'));
    await tester.pumpAndSettle();
    expect(find.text('Project Credentials'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Quotation Credentials'),
      'wifi-admin-2026',
    );
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();

    expect(updatedProjectId, 17);
    expect(updatedCredText, 'wifi-admin-2026');
    expect(find.text('Credentials updated successfully'), findsOneWidget);
    // Inline credentials box is removed from project card
    expect(find.text('wifi-admin-2026'), findsNothing);

    // Let floating snackbar dismiss before tapping card / buttons underneath
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Tapping the Pending card opens dynamic rev-project/17 details
    await tester.ensureVisible(find.text('Test lead 1'));
    await tester.tap(find.text('Test lead 1'));
    await tester.pumpAndSettle();
    expect(requestedDetailIds, contains(17));
    final verticalScrollable = find.byType(CustomScrollView).last;
    await tester.scrollUntilVisible(
      find.text('Dimmer Module'),
      200,
      scrollable: find.descendant(
        of: verticalScrollable,
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(find.text('Dimmer Module'), findsOneWidget);

    // Navigate back to dashboard
    await tester.scrollUntilVisible(
      find.byIcon(Icons.arrow_back_rounded),
      -200,
      scrollable: find.descendant(
        of: verticalScrollable,
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.ensureVisible(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    // Open Pending project Progress (installed checklist) -> work items + floor & service filters
    await tester.ensureVisible(find.text('Progress'));
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Work Items (2)'), findsOneWidget);
    expect(find.text('Filter by Floor'), findsOneWidget);
    expect(find.text('Filter by Service'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'All Floors'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'All Services'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Lighting'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Gate Automation'), findsOneWidget);

    // Filter by Service: Lighting -> shows Dimmer Module, hides Gate Sensor
    await tester.tap(find.widgetWithText(ChoiceChip, 'Lighting'));
    await tester.pumpAndSettle();
    expect(find.text('Showing 1'), findsOneWidget);
    expect(find.text('Dimmer Module'), findsOneWidget);
    expect(find.text('Gate Sensor'), findsNothing);

    // Reset service filter
    await tester.tap(find.widgetWithText(ChoiceChip, 'All Services'));
    await tester.pumpAndSettle();
    expect(find.text('Showing 2'), findsOneWidget);

    expect(find.text('Installation Progress'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('1 of 2 items installed'), findsOneWidget);
    expect(find.text('Quotation Summary & Terms'), findsNothing);
    expect(find.text('Project Info & Team'), findsNothing);
    // Amounts & item numbers (#1, #2) removed in Progress cards; Qty shown in top-right badge
    expect(find.text('#1'), findsNothing);
    expect(find.text('#2'), findsNothing);
    expect(find.text('Qty 2'), findsOneWidget);
    expect(find.text('₹8,000.00'), findsNothing);
    expect(find.text('₹16,000.00'), findsNothing);
    expect(find.text('₹4,500.00'), findsNothing);
    expect(find.text('1 / 2 Selected'), findsOneWidget);

    final installedScrollable = find.descendant(
      of: find.byType(CustomScrollView).last,
      matching: find.byType(Scrollable),
    ).first;

    // Toggle first checkbox (null -> checked = 1 -> 100%, applies light gradient)
    await tester.ensureVisible(find.byType(Checkbox).first);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(find.text('2 / 2 Selected'), findsOneWidget);
    final selectedCardContainers = tester
        .widgetList<Container>(
          find.ancestor(
            of: find.text('Dimmer Module'),
            matching: find.byType(Container),
          ),
        )
        .where((c) {
          final dec = c.decoration;
          return dec is BoxDecoration && dec.gradient is LinearGradient;
        })
        .toList();
    expect(selectedCardContainers, isNotEmpty);
    await tester.scrollUntilVisible(
      find.text('100%'),
      -200,
      scrollable: installedScrollable,
    );
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('2 of 2 items installed'), findsOneWidget);

    // Scroll to second card (Gate Sensor) and toggle its checkbox (1 -> unchecked = 0 -> 50%)
    await tester.scrollUntilVisible(
      find.text('Qty 1'),
      200,
      scrollable: installedScrollable,
    );
    expect(find.text('Qty 1'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byType(Checkbox).last,
      200,
      scrollable: installedScrollable,
    );
    await tester.ensureVisible(find.byType(Checkbox).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox).last);
    await tester.pumpAndSettle();
    expect(find.text('1 / 2 Selected'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('50%'),
      -200,
      scrollable: installedScrollable,
    );
    expect(find.text('50%'), findsOneWidget);

    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(installedProjectId, 17);
    expect(installedPayload, [
      {'id': 99, 'quotation_sub_isInstalled': 1},
      {'id': 100, 'quotation_sub_isInstalled': 0},
    ]);
    expect(find.text('Installed status updated successfully'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Switch to Completed tab: no buttons on card, no 2026-27 or Complete badge
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Guna Shekar'), findsOneWidget);
    expect(find.text('field team 1'), findsNothing);
    expect(find.text('PRO/2026-27/1'), findsOneWidget);
    expect(find.text('2026-10-22'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('PRO/2026-27/1')).dx >
          tester.getTopLeft(find.text('Guna Shekar')).dx,
      isTrue,
    );
    expect(
      tester.getTopLeft(find.text('PRO/2026-27/1')).dy <
          tester.getTopLeft(find.text('2026-10-22')).dy,
      isTrue,
    );
    expect(find.text('2026-27'), findsNothing);
    expect(find.text('Complete'), findsNothing);
    expect(find.text('Amount'), findsNothing);
    expect(find.text('₹8,79,376.00'), findsNothing);
    expect(find.text('Credentials'), findsNothing);
    expect(find.text('Progress'), findsNothing);
    expect(find.text('Installed'), findsNothing);
    expect(find.text('Details'), findsNothing);

    // Tapping Completed card opens dynamic rev-project/9 details
    await tester.ensureVisible(find.text('Guna Shekar'));
    await tester.tap(find.text('Guna Shekar'));
    await tester.pumpAndSettle();
    expect(requestedDetailIds, contains(9));
    expect(find.text('Quotation Summary & Terms'), findsOneWidget);
    final detailVerticalScrollable = find.descendant(
      of: find.byType(CustomScrollView).last,
      matching: find.byType(Scrollable),
    ).first;
    await tester.scrollUntilVisible(
      find.textContaining('Mr. Vinod Kumar K'),
      200,
      scrollable: detailVerticalScrollable,
    );
    expect(find.textContaining('Mr. Vinod Kumar K'), findsOneWidget);
    expect(find.text('Priority site handover'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Work Items (2)'),
      200,
      scrollable: detailVerticalScrollable,
    );
    expect(find.text('Work Items (2)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Bridge'),
      200,
      scrollable: detailVerticalScrollable,
    );
    expect(find.text('Bridge'), findsOneWidget);

    // Test floor filter chip in ProjectDetailPage
    await tester.scrollUntilVisible(
      find.text('First Floor'),
      -200,
      scrollable: detailVerticalScrollable,
    );
    await tester.ensureVisible(find.text('First Floor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('First Floor'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('1 Socket, 4 Control'),
      200,
      scrollable: detailVerticalScrollable,
    );
    expect(find.text('1 Socket, 4 Control'), findsOneWidget);
    expect(find.text('Bridge'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('All'),
      -200,
      scrollable: detailVerticalScrollable,
    );
    await tester.ensureVisible(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Bridge'),
      200,
      scrollable: detailVerticalScrollable,
    );
    expect(find.text('Bridge'), findsOneWidget);
  });

  testWidgets('LoginPage renders mobile login UI', (WidgetTester tester) async {
    await tester.pumpWidget(
      const GetMaterialApp(home: LoginPage()),
    );

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign In with OTP'), findsOneWidget);
  });

  testWidgets('MakcApp handles /Widget hot-restart initial route gracefully',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MakcApp(
        initialRoute: '/Widget',
        initialScreenBuilder: (_) => const LoginPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });

  final dcDetail5Json = {
    'data': {
      'id': 5,
      'year': '2026-27',
      'dc_no': '5',
      'dc_date': '2026-12-12',
      'dc_ref': 'DC/2026-27/5',
      'project_ref': 'PRO/2026-27/3',
      'project_ref_rev': 'PRO/2026-27/3.A',
      'dc_sales_id': 28,
      'field_name': 'field team 1',
      'field_mobile': '9999999964',
      'dc_status': 'Pending',
      'dc_remarks': 'test remarks',
      'created_by': 'superadmin',
      'subs': [
        {
          'id': 13,
          'dc_sub_product_id': 72,
          'product_name': 'Blind',
          'product_module': null,
          'product_image': null,
          'dc_sub_qnty': '2',
          'dc_sub_status': 'Pending',
        },
        {
          'id': 15,
          'dc_sub_product_id': 27,
          'product_name': 'Controller',
          'product_module': null,
          'product_image': null,
          'dc_sub_qnty': '1',
          'dc_sub_status': 'Pending',
        },
      ],
      'project': {
        'id': 8,
        'year': '2026-27',
        'quotation_date': '2026-12-10',
        'quotation_no': '3',
        'quotation_ref': 'PRO/2026-27/3',
        'quotation_date_rev': '2026-12-12',
        'quotation_ref_rev': 'PRO/2026-27/3.F',
        'prepared_name': 'Mr. Vinod Kumar K',
        'prepared_mobile': '7338504441',
        'sales_name': 'field team 1',
        'sales_mobile': '9999999964',
        'quotation_credentials': 'hhgy',
        'received_payment': 98887,
        'buyer_name': 'Test lead 1',
        'property_name': 'Independent House',
        'quotation_category_name': 'BLE, Brass, Common',
        'quotation_service_name': 'Audio, Lighting',
        'quotation_discount_amount': '7317.00',
        'quotation_consultancy_design': '13510.00',
        'quotation_installation_amount': '27020.00',
        'quotation_booing_confirmation': '60',
        'quotation_hardware': '30',
        'quotation_installation': '10',
        'quotation_amount': '303410.00',
        'quotation_status': 'Ongoing',
        'quotation_remarks': 'Test remarks',
        'payment': [
          {
            'id': 12,
            'quotation_ref': 'PRO/2026-27/3',
            'payment_date': '2026-12-10',
            'buyer_name': 'Test lead 1',
            'payment_type': 'Cash',
            'payment_amount': '88888.00',
            'payment_reference': 'test payment ref',
            'payment_remarks': 'payemnt remarkjs test',
          },
          {
            'id': 13,
            'quotation_ref': 'PRO/2026-27/3',
            'payment_date': '2026-12-10',
            'buyer_name': 'Test lead 1',
            'payment_type': 'NEFT / RTGS',
            'payment_amount': '9999.00',
            'payment_reference': 'test Payment Reference',
            'payment_remarks': 'test Payment Remarks',
          },
        ],
      },
    },
    'image_url': [
      {
        'image_for': 'No Image',
        'image_url':
            'https://makcautomations.com/crmapi/public/assets/images/no_image.jpg',
      },
      {
        'image_for': 'Product',
        'image_url':
            'https://makcautomations.com/crmapi/public/assets/images/product_images/',
      },
    ],
  };

  test('DcDetailModel parses dc/5 response with subs, project & payments', () {
    final detail = DcDetailModel.fromResponse(dcDetail5Json);
    expect(detail.dc.id, 5);
    expect(detail.dc.dcRef, 'DC/2026-27/5');
    expect(detail.dc.displayProjectRef, 'PRO/2026-27/3.A');
    expect(detail.dc.dcRemarks, 'test remarks');
    expect(detail.subs, hasLength(2));
    expect(detail.subs.first.productName, 'Blind');
    expect(detail.subs.first.dcSubQnty, '2');
    expect(detail.project, isNotNull);
    expect(detail.project!.project.buyerName, 'Test lead 1');
    expect(detail.receivedPayment, '98887');
    expect(detail.payments, hasLength(2));
    expect(detail.payments.first.paymentType, 'Cash');
  });

  testWidgets(
      'DcPage tabs enforce Pending (Accept/Cancel), Accept (Complete only), Cancel/Complete (Details only)',
      (WidgetTester tester) async {
    final dcPending = [
      DcModel.fromJson({
        'id': 5,
        'year': '2026-27',
        'dc_no': '5',
        'dc_date': '2026-12-12',
        'dc_ref': 'DC/2026-27/5',
        'project_ref': 'PRO/2026-27/3',
        'project_ref_rev': 'PRO/2026-27/3.A',
        'dc_sales_id': 28,
        'field_name': 'field team 1',
        'field_mobile': '9999999964',
        'dc_status': 'Pending',
      }),
      DcModel.fromJson({
        'id': 6,
        'year': '2026-27',
        'dc_no': '6',
        'dc_date': '2026-12-13',
        'dc_ref': 'DC/2026-27/6',
        'project_ref': 'PRO/2026-27/4',
        'project_ref_rev': 'PRO/2026-27/4.A',
        'dc_sales_id': 28,
        'field_name': 'field team 1',
        'field_mobile': '9999999964',
        'dc_status': 'Pending',
      }),
    ];
    final dcCancel = <DcModel>[];
    final dcComplete = <DcModel>[];

    final fetchedStatuses = <String>[];
    final statusUpdates = <Map<String, dynamic>>[];
    int? requestedDcDetailId;

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFFF5F7FB),
          body: DcPage(
            fetchDcList: (status, token) async {
              fetchedStatuses.add(status);
              if (status == 'Pending') {
                return {'code': 200, 'data': [...dcPending]};
              }
              if (status == 'Cancel') {
                return {'code': 200, 'data': [...dcCancel]};
              }
              return {'code': 200, 'data': [...dcComplete]};
            },
            updateDcStatus: (dcId, dcStatus, token) async {
              statusUpdates.add({'id': dcId, 'status': dcStatus});
              DcModel? existing;
              for (final list in [dcPending, dcCancel, dcComplete]) {
                final idx = list.indexWhere((d) => d.id == dcId);
                if (idx != -1) {
                  existing = list.removeAt(idx);
                  break;
                }
              }
              final moved = DcModel.fromJson({
                'id': dcId,
                'year': existing?.year ?? '2026-27',
                'dc_no': existing?.dcNo ?? '$dcId',
                'dc_date': existing?.dcDate ?? '2026-12-12',
                'dc_ref': existing?.dcRef ?? 'DC/2026-27/$dcId',
                'project_ref': existing?.projectRef ?? 'PRO/2026-27/3',
                'project_ref_rev': existing?.projectRefRev ?? 'PRO/2026-27/3.A',
                'field_name': existing?.fieldName ?? 'field team 1',
                'field_mobile': existing?.fieldMobile ?? '9999999964',
                'dc_status': dcStatus,
              });
              if (dcStatus == 'Cancel') dcCancel.add(moved);
              if (dcStatus == 'Complete') dcComplete.add(moved);
              return {'code': 200, 'message': 'Updated'};
            },
            fetchDcDetail: (dcId, token) async {
              requestedDcDetailId = dcId;
              return {
                'code': 200,
                'data': DcDetailModel.fromResponse(dcDetail5Json),
              };
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Delivery Challans (DC)'), findsOneWidget);
    expect(fetchedStatuses, containsAll(['Pending', 'Cancel', 'Complete']));
    expect(fetchedStatuses, isNot(contains('Accept')));
    expect(find.text('DC/2026-27/5'), findsOneWidget);
    expect(find.text('DC/2026-27/6'), findsOneWidget);

    // Pending cards show Accept, Cancel, Details buttons (and NO Status Update)
    expect(find.text('Status Update'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Accept'), findsNWidgets(2));
    expect(find.widgetWithText(OutlinedButton, 'Cancel'), findsNWidgets(2));
    expect(find.widgetWithText(ElevatedButton, 'Details'), findsNWidgets(2));

    // Open Pending DC #5 Details -> Received button appears at the bottom of DcDetailPage
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Details').first,
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Details').first);
    await tester.pumpAndSettle();

    expect(requestedDcDetailId, 5);
    expect(find.text('Challan Information'), findsOneWidget);
    expect(find.text('Field Team'), findsNothing);
    expect(find.text('Created By'), findsNothing);
    expect(find.text('₹3,03,410.00'), findsNothing);
    expect(find.text('DC Items (2)'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Received'), findsOneWidget);

    final dcDetailScrollable = find.descendant(
      of: find.byType(CustomScrollView).last,
      matching: find.byType(Scrollable),
    ).first;
    await tester.scrollUntilVisible(
      find.text('Blind'),
      200,
      scrollable: dcDetailScrollable,
    );
    expect(find.text('Blind'), findsOneWidget);
    expect(find.text('Qty 2'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Controller'),
      200,
      scrollable: dcDetailScrollable,
    );
    expect(find.text('Controller'), findsOneWidget);
    expect(find.text('Linked Project Details'), findsNothing);
    expect(find.text('Payments (2)'), findsNothing);

    // Tapping Received once in Pending Details sends 'Complete', shows confirmation, and disables the button
    final receivedFinder = find.widgetWithText(ElevatedButton, 'Received');
    expect(tester.widget<ElevatedButton>(receivedFinder).onPressed, isNotNull);
    await tester.tap(receivedFinder);
    await tester.pumpAndSettle();
    expect(statusUpdates.last, {'id': 5, 'status': 'Complete'});
    expect(find.text('DC status updated to Complete'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(receivedFinder).onPressed, isNull);

    // Dismiss snackbar and navigate back to DcPage -> DC #5 moved out of Pending into Complete
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byIcon(Icons.arrow_back_rounded),
      -200,
      scrollable: dcDetailScrollable,
    );
    await tester.ensureVisible(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    expect(find.text('DC/2026-27/5'), findsNothing);
    expect(find.text('DC/2026-27/6'), findsOneWidget);

    // Click Cancel on remaining Pending DC #6 -> hits PATCH dcs/6/status with Cancel
    await tester.ensureVisible(
      find.widgetWithText(OutlinedButton, 'Cancel').first,
    );
    await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel').first);
    await tester.pumpAndSettle();
    expect(statusUpdates.last, {'id': 6, 'status': 'Cancel'});
    expect(find.text('DC status updated to Cancel'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Switch to Cancel tab: no Status Update, Accept, Cancel, or Received buttons (only Details)
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('DC/2026-27/6'), findsOneWidget);
    expect(find.text('Status Update'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Accept'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Cancel'), findsNothing);
    expect(find.text('Received'), findsNothing);
    expect(find.widgetWithText(ElevatedButton, 'Details'), findsOneWidget);

    // Switch to Complete tab: DC #5 moved here, and its Details screen has NO Received button
    await tester.tap(find.text('Complete'));
    await tester.pumpAndSettle();
    expect(find.text('DC/2026-27/5'), findsOneWidget);
    expect(find.text('Received'), findsNothing);
    expect(find.widgetWithText(ElevatedButton, 'Details'), findsOneWidget);

    await tester.ensureVisible(find.text('Details'));
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.text('Challan Information'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Received'), findsNothing);
  });
}
