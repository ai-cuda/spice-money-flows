import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/theme.dart';
import '../l10n.dart';
import '../mock/m1_api.dart';
import 'ui.dart';

/// What is being paid for. Drives copy on every payment screen.
class PaymentPurpose {
  const PaymentPurpose({required this.amount, required this.title, required this.tag, required this.successTitle, required this.successNote, this.refundable = false, this.kind = PayKind.token});
  final int amount;
  final String title, tag, successTitle, successNote;
  final bool refundable;
  final PayKind kind;
}

enum PayKind { pennyDrop, token }

class PaymentResult {
  const PaymentResult(this.ref, this.app, this.at);
  final String ref, app;
  final DateTime at;
}

const _apps = ['BHIM', 'Google Pay', 'PhonePe', 'Paytm'];

/// Full payment journey: choose app (or QR) → waiting for the app → success receipt.
/// Returns the result when the user taps Continue on the receipt, or null if they back out.
Future<PaymentResult?> runPayment(BuildContext context, PaymentPurpose p, {bool viaQr = false}) async {
  String? app = 'QR';
  if (!viaQr) {
    app = await showSpiceSheet<String>(context, (ctx) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text(tr('Pay ${inr(p.amount)} using', '${inr(p.amount)} इससे भरें'), style: Ty.title.copyWith(color: C.textPrimary))),
        StatusPill(text: p.tag, tone: p.refundable ? Tone.ok : Tone.warn),
      ]),
      const SizedBox(height: SpiceSpace.s4),
      Text(tr('Choose the UPI app linked to your own bank account.', 'अपने बैंक खाते से जुड़ा UPI ऐप चुनें।'), style: Ty.body.copyWith(color: C.textSecondary)),
      const SizedBox(height: SpiceSpace.s12),
      for (final a in _apps)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Container(width: 44, height: 44, decoration: BoxDecoration(gradient: SpiceGradients.agentTicket, borderRadius: BorderRadius.circular(R.rMd)), child: Center(child: Text(a.substring(0, 1), style: Ty.title.copyWith(color: C.brandSecondary)))),
          title: Text(a, style: Ty.bodyStrong.copyWith(color: C.textPrimary)),
          trailing: Icon(Icons.chevron_right_rounded, color: C.textTertiary),
          onTap: () => Navigator.of(ctx).pop(a),
        ),
      const SizedBox(height: SpiceSpace.s4),
      Text(tr('App names are plain labels in this demo; no real payment happens.', 'इस डेमो में ऐप के नाम सिर्फ़ लेबल हैं; कोई असली भुगतान नहीं होता।'), style: Ty.label.copyWith(color: C.textTertiary, fontWeight: FontWeight.w500)),
    ]));
    if (app == null || !context.mounted) return null;
  }
  return Navigator.of(context).push<PaymentResult>(MaterialPageRoute(builder: (_) => PaymentPendingScreen(purpose: p, app: app!)));
}

/// "Complete the payment in <app>" / QR waiting screen. Polls the mocked backend and moves on by itself.
class PaymentPendingScreen extends StatefulWidget {
  const PaymentPendingScreen({super.key, required this.purpose, required this.app});
  final PaymentPurpose purpose;
  final String app;
  @override
  State<PaymentPendingScreen> createState() => _PaymentPendingScreenState();
}

class _PaymentPendingScreenState extends State<PaymentPendingScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();
  late final Timer _tick;
  int _left = 299;
  String? _error;

  bool get _qr => widget.app == 'QR';

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) { if (mounted && _left > 0) setState(() => _left--); });
    _poll();
  }

  Future<void> _poll() async {
    setState(() => _error = null);
    try {
      final ref = widget.purpose.kind == PayKind.pennyDrop ? await api.pennyDropRef() : await api.payToken(widget.purpose.amount);
      if (!mounted) return;
      final res = PaymentResult(ref, widget.app, DateTime.now());
      final done = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => PaymentSuccessScreen(purpose: widget.purpose, result: res)));
      if (!mounted) return;
      if (done == true) Navigator.of(context).pop(res);
    } on PaymentFailed catch (e) {
      if (!mounted) return;
      setState(() => _error = e.reason);
    }
  }

  @override
  void dispose() { _pulse.dispose(); _tick.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final mm = (_left ~/ 60).toString().padLeft(2, '0'), ss = (_left % 60).toString().padLeft(2, '0');
    return PageShell(
      title: widget.purpose.title,
      dock: _error != null
          ? Column(mainAxisSize: MainAxisSize.min, children: [
              PrimaryButton(label: tr('Try again', 'फिर से कोशिश करें'), onTap: _poll),
              const SizedBox(height: SpiceSpace.s8),
              TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Choose another app', 'दूसरा ऐप चुनें'), style: Ty.label.copyWith(color: C.textLink))),
            ])
          : SecondaryButton(label: tr('Cancel payment', 'भुगतान रद्द करें'), onTap: () => _confirmCancel(context)),
      child: ListView(children: [
        const SizedBox(height: SpiceSpace.s16),
        Center(child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.timer_outlined, size: 16, color: C.textLink),
          const SizedBox(width: SpiceSpace.s4),
          Text('$mm:$ss', style: Ty.bodyStrong.copyWith(color: C.textLink, fontFeatures: const [FontFeature.tabularFigures()])),
        ])),
        const SizedBox(height: SpiceSpace.s16),
        if (_error != null)
          _ErrorBlock(reason: _error!)
        else if (_qr)
          Center(child: Container(
            padding: const EdgeInsets.all(SpiceSpace.s16),
            decoration: BoxDecoration(color: C.bgSurface, borderRadius: BorderRadius.circular(R.rCard), boxShadow: [BoxShadow(color: C.bgInverse.withValues(alpha: 0.12), blurRadius: 24, offset: const Offset(0, 8))]),
            child: const FakeQr(size: 200),
          ))
        else
          SizedBox(
            height: 200,
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (_, _) => Stack(alignment: Alignment.center, children: [
                for (final k in [0.0, 0.5])
                  Opacity(
                    opacity: (1 - ((_pulse.value + k) % 1)).clamp(0.0, 1.0),
                    child: Container(width: 90 + 110 * ((_pulse.value + k) % 1), height: 90 + 110 * ((_pulse.value + k) % 1), decoration: BoxDecoration(shape: BoxShape.circle, color: C.brandSecondary.withValues(alpha: 0.12))),
                  ),
                Container(
                  width: 96, height: 96,
                  decoration: BoxDecoration(shape: BoxShape.circle, gradient: SpiceGradients.agentHeader, boxShadow: [BoxShadow(color: C.brandSecondary.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10))]),
                  child: Center(child: Text(widget.app.substring(0, 1), style: Ty.display.copyWith(color: C.textOnInverse))),
                ),
              ]),
            ),
          ),
        if (_error == null) Padding(
          padding: const EdgeInsets.fromLTRB(SpiceSpace.s24, SpiceSpace.s16, SpiceSpace.s24, 0),
          child: Column(children: [
            Text(_qr ? tr('Scan with any UPI app', 'किसी भी UPI ऐप से स्कैन करें') : tr('Complete the payment in ${widget.app}', '${widget.app} में भुगतान पूरा करें'), textAlign: TextAlign.center, style: Ty.headline.copyWith(color: C.textPrimary)),
            const SizedBox(height: SpiceSpace.s8),
            Text(_qr ? tr('Use another phone to scan. We\'ll move ahead as soon as it\'s paid.', 'दूसरे फ़ोन से स्कैन करें। भुगतान होते ही हम आगे बढ़ जाएंगे।') : tr('Approve ${inr(widget.purpose.amount)} with your UPI PIN. Come back here — we\'ll move ahead by ourselves.', 'UPI PIN से ${inr(widget.purpose.amount)} मंज़ूर करें। यहीं लौटें — हम खुद आगे बढ़ जाएंगे।'), textAlign: TextAlign.center, style: Ty.body.copyWith(color: C.textSecondary)),
          ]),
        ),
        CardBox(
          padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s16, vertical: SpiceSpace.s4),
          child: Column(children: [
            KV(tr('Paying to', 'भुगतान किसे'), 'Spice Money'),
            KV(tr('For', 'किसलिए'), widget.purpose.title),
            KV(tr('Amount', 'राशि'), inr(widget.purpose.amount), strong: true, last: true),
          ]),
        ),
        if (_error == null) Padding(
          padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s16, SpiceSpace.s20, 0),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: C.brandSecondary)),
            const SizedBox(width: SpiceSpace.s8),
            Text(tr('Waiting for payment… don\'t close this screen', 'भुगतान का इंतज़ार… यह स्क्रीन बंद न करें'), style: Ty.label.copyWith(color: C.textSecondary)),
          ]),
        ),
      ]),
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final yes = await showSpiceSheet<bool>(context, (ctx) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(tr('Cancel this payment?', 'यह भुगतान रद्द करें?'), style: Ty.title.copyWith(color: C.textPrimary)),
      const SizedBox(height: SpiceSpace.s8),
      Text(tr('If money was already taken, it will come back to your account.', 'अगर पैसे कट गए हैं, तो वे आपके खाते में वापस आएंगे।'), style: Ty.body.copyWith(color: C.textSecondary)),
      const SizedBox(height: SpiceSpace.s20),
      PrimaryButton(label: tr('Keep waiting', 'इंतज़ार करें'), arrow: false, onTap: () => Navigator.of(ctx).pop(false)),
      const SizedBox(height: SpiceSpace.s12),
      SecondaryButton(label: tr('Yes, cancel', 'हाँ, रद्द करें'), onTap: () => Navigator.of(ctx).pop(true)),
    ]));
    if (yes == true && context.mounted) Navigator.of(context).pop();
  }
}

class _ErrorBlock extends StatelessWidget {
  const _ErrorBlock({required this.reason});
  final String reason;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s24),
      child: Column(children: [
        Container(width: 96, height: 96, decoration: BoxDecoration(shape: BoxShape.circle, color: C.statusDangerBg), child: Icon(Icons.close_rounded, size: 52, color: C.statusDangerText)),
        const SizedBox(height: SpiceSpace.s16),
        Text(tr('Payment didn\'t go through', 'भुगतान नहीं हुआ'), textAlign: TextAlign.center, style: Ty.headline.copyWith(color: C.textPrimary)),
        const SizedBox(height: SpiceSpace.s8),
        Text(reason, textAlign: TextAlign.center, style: Ty.body.copyWith(color: C.textSecondary)),
      ]),
    );
  }
}

/// Payment receipt with a celebration moment.
class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key, required this.purpose, required this.result});
  final PaymentPurpose purpose;
  final PaymentResult result;
  @override
  Widget build(BuildContext context) {
    final t = result.at;
    String two(int v) => v.toString().padLeft(2, '0');
    final h12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final when = '${two(t.day)}/${two(t.month)}/${t.year}, $h12:${two(t.minute)} ${t.hour < 12 ? 'AM' : 'PM'}';
    return PopScope(
      canPop: false,
      child: PageShell(
        title: '',
        showBack: false,
        dock: PrimaryButton(label: tr('Continue', 'आगे बढ़ें'), onTap: () => Navigator.of(context).pop(true)),
        child: ListView(children: [
          const Center(child: SuccessBurst(size: 96)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s24),
            child: Column(children: [
              Text(inr(purpose.amount), style: Ty.display.copyWith(fontSize: 44, height: 1.1, color: C.textAmount)),
              const SizedBox(height: SpiceSpace.s4),
              Text(purpose.successTitle, textAlign: TextAlign.center, style: Ty.headline.copyWith(color: C.textPrimary)),
              const SizedBox(height: SpiceSpace.s8),
              Text(purpose.successNote, textAlign: TextAlign.center, style: Ty.body.copyWith(color: C.textSecondary)),
            ]),
          ),
          CardBox(
            padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s16, vertical: SpiceSpace.s4),
            child: Column(children: [
              KV(tr('Paid to', 'किसे भरा'), 'Spice Money'),
              KV(tr('Paid via', 'किससे भरा'), result.app == 'QR' ? 'UPI QR' : result.app),
              KV(tr('UPI ref.', 'UPI रेफ़.'), result.ref),
              KV(tr('Date & time', 'तारीख और समय'), when, last: true),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(SpiceSpace.s16, SpiceSpace.s12, SpiceSpace.s16, 0),
            child: Center(child: StatusPill(text: purpose.tag, tone: purpose.refundable ? Tone.ok : Tone.warn)),
          ),
          Padding(
            padding: const EdgeInsets.only(top: SpiceSpace.s12),
            child: Center(child: Text(tr('Demo build — not a real payment record', 'डेमो ऐप — यह असली भुगतान रिकॉर्ड नहीं है'), style: Ty.label.copyWith(color: C.textTertiary, fontWeight: FontWeight.w500))),
          ),
        ]),
      ),
    );
  }
}
