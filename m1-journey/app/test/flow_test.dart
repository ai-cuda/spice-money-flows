import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spice_m1_demo/main.dart';
import 'package:spice_m1_demo/mock/m1_api.dart';

Future<void> loadFonts() async {
  for (final fam in ['Noto Sans', 'Noto Sans Devanagari']) {
    final l = FontLoader(fam);
    for (final w in [500, 700, 800]) {
      final f = File('assets/fonts/${fam.replaceAll(' ', '')}-$w.ttf');
      l.addFont(Future.value(ByteData.view(f.readAsBytesSync().buffer)));
    }
    await l.load();
  }
  // Material icons
  final mi = FontLoader('MaterialIcons');
  final p = '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/sdk/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  mi.addFont(Future.value(ByteData.view(File(p).readAsBytesSync().buffer)));
  await mi.load();
}

int shot = 0;
String prefix = 'a';
Future<void> snap(WidgetTester t, String name) async {
  await t.pump(const Duration(milliseconds: 900));
  shot++;
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('shots/$prefix${shot.toString().padLeft(2, '0')}_$name.png'));
}

Future<void> tapText(WidgetTester t, String text) async {
  final f = find.textContaining(text);
  expect(f, findsWidgets, reason: 'no "$text" on screen');
  await t.tap(f.last, warnIfMissed: false);
  await t.pump(const Duration(milliseconds: 400));
}

Future<void> camReady(WidgetTester t) async { await t.runAsync(() => Future.delayed(const Duration(milliseconds: 300))); await t.pump(const Duration(milliseconds: 100)); }

Future<void> wait(WidgetTester t, [int ms = 2600]) async { for (var i = 0; i < ms ~/ 200; i++) { await t.pump(const Duration(milliseconds: 200)); } }

void main() {
  setUpAll(loadFonts);

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(824, 1784);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(const M1DemoApp());
    await t.pump();
  }

  Future<void> toOtpAndAuto(WidgetTester t, {bool shots = false}) async {
    await tapText(t, 'Create new account'); await wait(t, 800);
    if (shots) await snap(t, 'mobile');
    await tapText(t, 'Send OTP'); await wait(t, 1200);
    await wait(t, 1400);
    if (shots) await snap(t, 'otp_sms_arriving');
    await wait(t, 1000);
    if (shots) await snap(t, 'otp_autofilled_cta_filling');
    await wait(t, 4200); // 3 s auto-progress + verify
    expect(find.textContaining('Do you know a Spice Money distributor'), findsOneWidget);
  }

  testWidgets('high-rejection cohort: full journey', (t) async {
    demo.gpsPincode = '273001';
    await start(t);
    await t.runAsync(() async { for (final a in ['assets/img/spice_money_logo.png','assets/img/verification_agent.png','assets/img/ic_shop.png','assets/img/ic_pan.png','assets/img/ic_aadhaar.png','assets/img/ic_bank.png','assets/img/ic_visit.png','assets/img/shop_front.jpg']) { await precacheImage(AssetImage(a), t.element(find.byType(Scaffold).first)); } });
    await snap(t, 'welcome');
    await toOtpAndAuto(t, shots: true);
    await snap(t, 'distributor_question');
    await tapText(t, 'Yes'); await wait(t, 600);
    await t.enterText(find.byType(TextField), 'SMD40217'); await wait(t, 1400);
    await snap(t, 'distributor_found');
    await tapText(t, 'Continue'); await wait(t);
    expect(lead.highRisk, isTrue);
    await snap(t, 'steps_5');
    await tapText(t, 'Get started'); await wait(t, 800);
    await tapText(t, 'Yes, I\'m at my shop'); await wait(t);
    await snap(t, 'shop_served');
    await tapText(t, 'Confirm shop location'); await wait(t); await camReady(t);
    await t.tap(find.byKey(const Key('torch'))); await t.pump(const Duration(milliseconds: 300));
    await snap(t, 'camera_torch_on');
    await t.tap(find.byKey(const Key('shutter'))); await wait(t, 1200);
    await snap(t, 'photo_review');
    await tapText(t, 'Use this photo'); await wait(t);
    await tapText(t, 'Confirm PAN'); await wait(t);
    await tapText(t, 'Verify Aadhaar'); await wait(t);
    await snap(t, 'bank');
    await tapText(t, 'Pay ₹1 & verify'); await wait(t, 800);
    await snap(t, 'bank_upi_sheet');
    await tapText(t, 'BHIM'); await wait(t, 1200);
    await snap(t, 'bank_pending');
    await wait(t, 2600);
    await snap(t, 'bank_success');
    await tapText(t, 'Continue'); await wait(t, 1200);
    await snap(t, 'token');
    await tapText(t, 'Pay ₹99'); await wait(t, 800);
    await tapText(t, 'PhonePe'); await wait(t, 1000);
    await snap(t, 'token_pending');
    await wait(t, 3000);
    await snap(t, 'token_success');
    await tapText(t, 'Continue'); await wait(t, 2000);
    await snap(t, 'submitted_with_slot');
    await t.drag(find.byType(ListView).first, const Offset(0, -400)); await wait(t, 600);
    await snap(t, 'submitted_scrolled');
    await tapText(t, 'Confirm'); await wait(t, 1800);
    await snap(t, 'all_set_confetti');
    await wait(t, 4000);
    await snap(t, 'all_set');
    await t.drag(find.byType(ListView).first, const Offset(0, -500)); await wait(t, 600);
    await snap(t, 'all_set_scrolled');
    await tapText(t, 'Done'); await wait(t, 1200);
    await snap(t, 'status');
  });

  testWidgets('standard cohort, auto-assigned distributor, pincode fix, QR penny drop', (t) async {
    prefix = 'b'; shot = 0;
    demo.gpsPincode = '845401';
    await start(t);
    await toOtpAndAuto(t);
    await tapText(t, 'No'); await wait(t, 600);
    await snap(t, 'distributor_no');
    await tapText(t, 'Continue'); await wait(t);
    await snap(t, 'auto_assigned');
    await tapText(t, 'Okay'); await wait(t, 800);
    expect(lead.highRisk, isFalse);
    expect(lead.autoAssigned, isTrue);
    await tapText(t, 'Get started'); await wait(t, 800);
    await tapText(t, 'Yes, I\'m at my shop'); await wait(t, 3000);
    await snap(t, 'not_served_sheet');
    await tapText(t, 'Update pincode'); await wait(t, 800);
    await t.enterText(find.byType(TextField).last, '273001'); await t.pump();
    await tapText(t, 'Check & continue'); await wait(t, 3000);
    await tapText(t, 'Confirm shop location'); await wait(t);
    await snap(t, 'pan_4steps');
    await tapText(t, 'Confirm PAN'); await wait(t);
    await tapText(t, 'Verify Aadhaar'); await wait(t);
    await tapText(t, 'Pay from another phone'); await wait(t, 1200);
    await snap(t, 'bank_qr_pending');
    await wait(t, 2600);
    await tapText(t, 'Continue'); await wait(t, 2000);
    await snap(t, 'submitted_standard');
    await tapText(t, 'Confirm'); await wait(t, 6000);
    await snap(t, 'all_set_standard');
  });

  testWidgets('payment failure then retry', (t) async {
    prefix = 'c'; shot = 0;
    demo.gpsPincode = '273001';
    demo.failPaymentOnce = true;
    await start(t);
    await toOtpAndAuto(t);
    await tapText(t, 'Yes'); await wait(t, 600);
    await t.enterText(find.byType(TextField), 'SMD40217'); await wait(t, 1400);
    await tapText(t, 'Continue'); await wait(t);
    await tapText(t, 'Get started'); await wait(t, 800);
    await tapText(t, 'Yes, I\'m at my shop'); await wait(t);
    await tapText(t, 'Confirm shop location'); await wait(t); await camReady(t);
    await t.tap(find.byKey(const Key('shutter'))); await wait(t, 1200);
    await tapText(t, 'Use this photo'); await wait(t);
    await tapText(t, 'Confirm PAN'); await wait(t);
    await tapText(t, 'Verify Aadhaar'); await wait(t);
    await tapText(t, 'Pay ₹1 & verify'); await wait(t, 800);
    await tapText(t, 'BHIM'); await wait(t, 4000);
    await tapText(t, 'Continue'); await wait(t, 1200);
    await tapText(t, 'Pay ₹99'); await wait(t, 800);
    await tapText(t, 'Paytm'); await wait(t, 4000);
    await snap(t, 'token_failed');
    await tapText(t, 'Try again'); await wait(t, 4000);
    await snap(t, 'token_success_after_retry');
    demo.failPaymentOnce = false;
  });

  testWidgets('Hindi toggle mid-flow', (t) async {
    prefix = 'd'; shot = 0;
    demo.gpsPincode = '273001'; demo.failPaymentOnce = false;
    await start(t);
    await t.runAsync(() async { for (final a in ['assets/img/spice_money_logo.png','assets/img/verification_agent.png','assets/img/ic_shop.png','assets/img/ic_pan.png','assets/img/ic_aadhaar.png','assets/img/ic_bank.png','assets/img/ic_visit.png']) { await precacheImage(AssetImage(a), t.element(find.byType(Scaffold).first)); } });
    await t.tap(find.byKey(const Key('lang')).first); await t.pump(const Duration(milliseconds: 300));
    await snap(t, 'welcome_hi');
    await tapText(t, 'नया खाता बनाएं'); await wait(t, 800);
    await tapText(t, 'OTP भेजें'); await wait(t, 1200); await wait(t, 6600);
    await tapText(t, 'हाँ'); await wait(t, 600);
    await t.enterText(find.byType(TextField), 'SMD40217'); await wait(t, 1400);
    await snap(t, 'distributor_hi');
    await tapText(t, 'आगे बढ़ें'); await wait(t);
    await snap(t, 'steps_timeline_hi');
    await t.tap(find.byKey(const Key('lang')).first); await t.pump(const Duration(milliseconds: 300));
    await snap(t, 'steps_timeline_en');
    await tapText(t, 'Get started'); await wait(t, 800);
    await tapText(t, 'Yes, I\'m at my shop'); await wait(t);
    await tapText(t, 'Confirm shop location'); await wait(t); await camReady(t);
    await t.tap(find.byKey(const Key('shutter'))); await wait(t, 1200);
    await tapText(t, 'Use this photo'); await wait(t);
    await snap(t, 'pan_card');
    await tapText(t, 'Confirm PAN'); await wait(t);
    await tapText(t, 'Verify Aadhaar'); await wait(t);
    await tapText(t, 'Pay ₹1 & verify'); await wait(t, 800);
    await snap(t, 'sheet_navbar_clear');
    await tapText(t, 'BHIM'); await wait(t, 4000);
    await tapText(t, 'Continue'); await wait(t, 1200);
    await tapText(t, 'Pay ₹99'); await wait(t, 800);
    await tapText(t, 'PhonePe'); await wait(t, 4000);
    await tapText(t, 'Continue'); await wait(t, 2000);
    await tapText(t, 'Confirm'); await wait(t, 6000);
    await snap(t, 'all_set_agent');
    await t.tap(find.byKey(const Key('lang')).first); await t.pump(const Duration(milliseconds: 600));
    await snap(t, 'all_set_agent_hi');
  });
}
