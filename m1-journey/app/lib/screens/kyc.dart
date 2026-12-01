import 'package:flutter/material.dart';
import '../theme/theme.dart';
import '../l10n.dart';
import '../mock/m1_api.dart';
import 'ui.dart';
import 'flow.dart';
import 'payment.dart';

/// PAN, Aadhaar and Bank are unchanged from today's journey; shown in the new styling only.
class PanScreen extends StatefulWidget {
  const PanScreen({super.key});
  @override
  State<PanScreen> createState() => _PanScreenState();
}

class _PanScreenState extends State<PanScreen> {
  bool _busy = false;
  Future<void> _go() async {
    setState(() => _busy = true);
    await api.confirmPan();
    if (!mounted) return;
    setState(() => _busy = false);
    lead.panDone = true;
    afterPan(context);
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'PAN',
      step: 2, totalSteps: lead.totalSteps, stepLabel: 'PAN', nextLabel: tr('Next: Aadhaar', 'अगला: आधार'),
      dock: PrimaryButton(label: tr('Confirm PAN', 'PAN पक्का करें'), busy: _busy, onTap: _go),
      child: ListView(children: [
        Headline(tr('Confirm your PAN', 'अपना PAN पक्का करें'), sub: tr('We found this PAN using your mobile number.', 'आपके मोबाइल नंबर से यह PAN मिला है।')),
        const Padding(padding: EdgeInsets.fromLTRB(SpiceSpace.s16, SpiceSpace.s20, SpiceSpace.s16, 0), child: PanCardView()),
        Padding(
          padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s16, SpiceSpace.s20, 0),
          child: Row(children: [Icon(Icons.check_circle_rounded, size: 18, color: C.statusSuccessFill), const SizedBox(width: SpiceSpace.s8), Expanded(child: Text(tr('Name matches your mobile number records', 'नाम आपके मोबाइल नंबर के रिकॉर्ड से मेल खाता है'), style: Ty.label.copyWith(color: C.statusSuccessText)))]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s16, SpiceSpace.s20, 0),
          child: Text(tr('Not your PAN? Enter your PAN number', 'आपका PAN नहीं? अपना PAN नंबर डालें'), style: Ty.label.copyWith(color: C.textLink)),
        ),
      ]),
    );
  }
}

class AadhaarScreen extends StatefulWidget {
  const AadhaarScreen({super.key});
  @override
  State<AadhaarScreen> createState() => _AadhaarScreenState();
}

class _AadhaarScreenState extends State<AadhaarScreen> {
  final _no = TextEditingController(text: '5241 8830 6612');
  String _mode = 'Face scan';
  bool _consent = true, _busy = false;

  Future<void> _go() async {
    if (!_consent) { toast(context, tr('Please accept Aadhaar consent terms', 'कृपया आधार सहमति स्वीकार करें')); return; }
    setState(() => _busy = true);
    await api.verifyAadhaar();
    if (!mounted) return;
    setState(() => _busy = false);
    lead.aadhaarDone = true;
    afterAadhaar(context);
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: tr('Aadhaar', 'आधार'),
      step: 3, totalSteps: lead.totalSteps, stepLabel: tr('Aadhaar', 'आधार'), nextLabel: tr('Next: Bank', 'अगला: बैंक'),
      dock: PrimaryButton(label: tr('Verify Aadhaar', 'आधार जाँचें'), busy: _busy, onTap: _go),
      child: ListView(children: [
        Headline(tr('Verify your Aadhaar', 'अपना आधार जाँचें'), sub: 'We\'ll fetch your details from UIDAI.'),
        Padding(padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s20, SpiceSpace.s20, 0), child: SpiceField(controller: _no, label: tr('Aadhaar number', 'आधार नंबर'), keyboard: TextInputType.number, maxLength: 14)),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('VERIFY WITH', 'इससे जाँचें'), style: Ty.overline.copyWith(color: C.textTertiary)),
            const SizedBox(height: SpiceSpace.s12),
            Row(children: [
              for (final m in const [('OTP', Icons.sms_outlined), ('Face scan', Icons.face_retouching_natural), ('Fingerprint', Icons.fingerprint)])
                Expanded(child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s4),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(R.rLg),
                    onTap: () => setState(() => _mode = m.$1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: SpiceSpace.s12),
                      decoration: BoxDecoration(
                        gradient: _mode == m.$1 ? SpiceGradients.agentTicket : null,
                        borderRadius: BorderRadius.circular(R.rLg),
                        border: Border.all(color: _mode == m.$1 ? C.borderFocus : C.borderDefault, width: 1.5),
                      ),
                      child: Column(children: [Icon(m.$2, color: _mode == m.$1 ? C.brandSecondary : C.textSecondary), const SizedBox(height: SpiceSpace.s4), Text(switch (m.$1) { 'Face scan' => tr('Face scan', 'चेहरा स्कैन'), 'Fingerprint' => tr('Fingerprint', 'फ़िंगरप्रिंट'), _ => 'OTP' }, style: Ty.label.copyWith(color: C.textPrimary))]),
                    ),
                  ),
                )),
            ]),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(SpiceSpace.s8, SpiceSpace.s8, SpiceSpace.s20, 0),
          child: Row(children: [
            Checkbox(value: _consent, activeColor: C.brandSecondary, onChanged: (v) => setState(() => _consent = v ?? false)),
            Expanded(child: Text(tr('I (Spice Money Adhikari) accept Aadhaar Consent', 'मैं (स्पाइस मनी अधिकारी) आधार सहमति स्वीकार करता/करती हूँ'), style: Ty.label.copyWith(color: C.textSecondary))),
          ]),
        ),
      ]),
    );
  }
}

class BankScreen extends StatefulWidget {
  const BankScreen({super.key});
  @override
  State<BankScreen> createState() => _BankScreenState();
}

class _BankScreenState extends State<BankScreen> {
  bool _busy = false;
  Future<void> _go({bool qr = false}) async {
    final res = await runPayment(context, PaymentPurpose(
      amount: 1, title: tr('Bank verification', 'बैंक जाँच'), tag: tr('Refundable', 'वापसी योग्य'), refundable: true, kind: PayKind.pennyDrop,
      successTitle: tr('Bank account verified', 'बैंक खाता जाँच हो गया'),
      successNote: tr('State Bank of India · A/c XXXXXX4418 is in the name RAMESH KUMAR YADAV. Your ₹1 goes back to the same account.', 'स्टेट बैंक ऑफ़ इंडिया · खाता XXXXXX4418, RAMESH KUMAR YADAV के नाम पर है। आपका ₹1 उसी खाते में वापस आएगा।'),
    ), viaQr: qr);
    if (res == null || !mounted) return;
    lead.bankDone = true; lead.pennyRef = res.ref;
    setState(() => _busy = true);
    await afterBank(context);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: tr('Bank account', 'बैंक खाता'),
      step: 4, totalSteps: lead.totalSteps, stepLabel: tr('Bank', 'बैंक'), nextLabel: lead.highRisk ? tr('Next: visit fee', 'अगला: विज़िट फ़ीस') : tr('Last step', 'आखिरी चरण'),
      dock: Column(mainAxisSize: MainAxisSize.min, children: [
        PrimaryButton(label: tr('Pay ₹1 & verify', '₹1 भरें और जाँचें'), busy: _busy, onTap: _go),
        const SizedBox(height: SpiceSpace.s8),
        TextButton(onPressed: () => _go(qr: true), child: Text(tr('Pay from another phone with a QR', 'दूसरे फ़ोन से QR द्वारा भरें'), style: Ty.label.copyWith(color: C.textLink))),
      ]),
      child: ListView(children: [
        Headline(tr('Link your bank account', 'अपना बैंक खाता जोड़ें'), sub: tr('It must be in your name and UPI enabled.', 'खाता आपके नाम पर और UPI वाला होना चाहिए।')),
        CardBox(
          gradient: SpiceGradients.agentTicket,
          child: Row(children: [
            Container(width: 48, height: 48, decoration: BoxDecoration(color: C.bgSurface, borderRadius: BorderRadius.circular(R.rMd)), child: Icon(Icons.account_balance_outlined, color: C.brandSecondary)),
            const SizedBox(width: SpiceSpace.s12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('State Bank of India', style: Ty.bodyStrong.copyWith(color: C.textPrimary)),
              Text('A/c XXXXXX4418 · SBIN0001234', style: Ty.label.copyWith(color: C.textSecondary)),
            ])),
            Icon(Icons.radio_button_checked, color: C.borderFocus),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(SpiceSpace.s16, SpiceSpace.s16, SpiceSpace.s16, 0),
          child: NoteBox(child: Text.rich(TextSpan(children: [TextSpan(text: tr('₹1 refundable ', '₹1 वापसी योग्य '), style: Ty.label.copyWith(color: C.textPrimary)), TextSpan(text: tr('penny drop confirms the account is yours. Same as today.', 'जाँच से पता चलता है कि खाता आपका है। पहले जैसा ही।'))]))),
        ),
      ]),
    );
  }
}


/// PAN card rendition of the fetched details (masked; no emblem, photo or signature — not a usable document).
class PanCardView extends StatelessWidget {
  const PanCardView({super.key});
  @override
  Widget build(BuildContext context) {
    Widget field(String label, String value, {bool big = false}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: Ty.overline.copyWith(color: C.textTertiary, fontSize: 9)),
          Text(value, style: (big ? Ty.title.copyWith(letterSpacing: 2.2) : Ty.bodyStrong).copyWith(color: C.textPrimary)),
        ]);
    return AspectRatio(
      aspectRatio: 1.586,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: SpiceGradients.agentPeriwinkle,
          borderRadius: BorderRadius.circular(R.rXl),
          boxShadow: [BoxShadow(color: C.brandSecondary.withValues(alpha: 0.22), blurRadius: 28, offset: const Offset(0, 12))],
        ),
        child: Stack(children: [
          Positioned(right: -50, bottom: -60, child: Container(width: 200, height: 200, decoration: BoxDecoration(shape: BoxShape.circle, color: C.bgSurface.withValues(alpha: 0.18)))),
          Positioned(left: -30, top: -70, child: Container(width: 160, height: 160, decoration: BoxDecoration(shape: BoxShape.circle, color: C.bgSurface.withValues(alpha: 0.14)))),
          Padding(
            padding: const EdgeInsets.all(SpiceSpace.s16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(tr('PERMANENT ACCOUNT NUMBER', 'स्थायी लेखा संख्या'), style: Ty.overline.copyWith(color: C.textPrimary))),
                StatusPill(text: tr('Verified', 'जाँचा गया'), icon: Icons.verified_rounded),
              ]),
              const Spacer(),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Container(
                  width: 64, height: 78,
                  decoration: BoxDecoration(color: C.bgSurface.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(R.rMd), border: Border.all(color: C.bgSurface, width: 2)),
                  child: Icon(Icons.person_rounded, size: 48, color: C.brandSecondary.withValues(alpha: 0.45)),
                ),
                const SizedBox(width: SpiceSpace.s16),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  field(tr('NAME', 'नाम'), 'RAMESH KUMAR YADAV'),
                  const SizedBox(height: SpiceSpace.s4),
                  field(tr('DATE OF BIRTH', 'जन्म तिथि'), 'XX/XX/1987'),
                ])),
              ]),
              const SizedBox(height: SpiceSpace.s12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s12, vertical: SpiceSpace.s8),
                decoration: BoxDecoration(color: C.bgSurface.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(R.rMd)),
                child: Row(children: [
                  Expanded(child: field(tr('PAN', 'PAN'), 'XXXPY4321K', big: true)),
                  Icon(Icons.lock_outline_rounded, size: 16, color: C.textTertiary),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
