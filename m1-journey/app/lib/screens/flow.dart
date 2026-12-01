import 'package:flutter/material.dart';
import '../l10n.dart';
import '../mock/m1_api.dart';
import 'kyc.dart';
import 'cpv.dart';
import 'shop.dart';

export 'shop.dart' show ShopLocationEntry;

/// Step names for the progress bar; the high-rejection cohort gets a 5th step (visit fee).
List<String> stepNames() => [
      tr('Shop location', 'दुकान की लोकेशन'),
      'PAN',
      tr('Aadhaar', 'आधार'),
      tr('Bank account', 'बैंक खाता'),
      if (lead.highRisk) tr('Visit fee', 'विज़िट फ़ीस'),
    ];

void go(BuildContext context, Widget screen) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

void afterShop(BuildContext context) => go(context, lead.highRisk ? const ShopPhotoCaptureScreen() : const PanScreen());
void afterPhoto(BuildContext context) => go(context, const PanScreen());
void afterPan(BuildContext context) => go(context, const AadhaarScreen());
void afterAadhaar(BuildContext context) => go(context, const BankScreen());

Future<void> afterBank(BuildContext context) async {
  if (lead.highRisk) { go(context, const TokenScreen()); return; }
  lead.applicationNo = await api.finalSubmit();
  if (!context.mounted) return;
  Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const SubmittedScreen()), (r) => r.isFirst);
}
