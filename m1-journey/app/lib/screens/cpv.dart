import 'package:flutter/material.dart';
import '../theme/theme.dart';
import '../l10n.dart';
import '../mock/m1_api.dart';
import 'ui.dart';
import 'payment.dart';
import 'allset.dart';

// ───────── Date / slot helpers ─────────
List<String> get _wd => hindi.value ? const ['सोम', 'मंगल', 'बुध', 'गुरु', 'शुक्र', 'शनि', 'रवि'] : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
List<String> get _mon => hindi.value ? const ['जन', 'फ़र', 'मार्च', 'अप्रै', 'मई', 'जून', 'जुला', 'अग', 'सित', 'अक्टू', 'नव', 'दिस'] : const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
String dayLabel(DateTime d) => '${_wd[d.weekday - 1]} ${d.day} ${_mon[d.month - 1]}';
String wdShort(DateTime d) => _wd[d.weekday - 1];
String monShort(DateTime d) => _mon[d.month - 1];

class VisitWindow {
  const VisitWindow(this.id, this.time, this.icon);
  final String id, time;
  final IconData icon;
  String get name => switch (id) { 'm' => tr('Morning', 'सुबह'), 'a' => tr('Afternoon', 'दोपहर'), _ => tr('Evening', 'शाम') };
}

const visitWindows = [VisitWindow('m', '9 AM – 12 PM', Icons.wb_sunny_outlined), VisitWindow('a', '12 PM – 4 PM', Icons.light_mode_outlined), VisitWindow('e', '4 PM – 8 PM', Icons.wb_twilight_outlined)];

/// High-rejection cohort only: ₹99 non-refundable token toward the ₹499 CPV fee.
class TokenScreen extends StatefulWidget {
  const TokenScreen({super.key});
  @override
  State<TokenScreen> createState() => _TokenScreenState();
}

class _TokenScreenState extends State<TokenScreen> {
  String _via = 'upi';
  bool _busy = false;

  Future<void> _pay() async {
    final amt = demo.tokenAmount, fee = demo.cpvFee;
    final res = await runPayment(context, PaymentPurpose(
      amount: amt, title: tr('Verification fee', 'जाँच फ़ीस'), tag: tr('Non-refundable', 'वापसी नहीं होगी'), kind: PayKind.token,
      successTitle: tr('Visit fee paid', 'विज़िट फ़ीस भर दी गई'),
      successNote: tr('${inr(amt)} of your ${inr(fee)} verification fee is paid. Keep ${inr(fee - amt)} ready for the visit.', 'आपकी ${inr(fee)} जाँच फ़ीस में से ${inr(amt)} भर दिए गए। विज़िट के लिए ${inr(fee - amt)} तैयार रखें।'),
    ), viaQr: _via == 'qr');
    if (res == null || !mounted) return;
    setState(() => _busy = true);
    lead.tokenRef = res.ref;
    lead.applicationNo = await api.finalSubmit();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const SubmittedScreen()), (r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final amt = demo.tokenAmount, fee = demo.cpvFee;
    return PageShell(
      title: tr('Verification fee', 'जाँच फ़ीस'),
      step: 5, totalSteps: lead.totalSteps, stepLabel: tr('Visit fee', 'विज़िट फ़ीस'), nextLabel: tr('Last step', 'आखिरी चरण'),
      dock: PrimaryButton(label: tr('Pay ${inr(amt)}', '${inr(amt)} भरें'), busy: _busy, onTap: _pay),
      child: ListView(children: [
        SizedBox(
          height: 160,
          child: Stack(alignment: Alignment.center, children: [
            Container(width: 250, height: 140, decoration: BoxDecoration(gradient: SpiceGradients.agentBlush, borderRadius: BorderRadius.circular(R.rPill))),
            Column(mainAxisSize: MainAxisSize.min, children: [
              Text(tr('PAY NOW TO BOOK YOUR VISIT', 'विज़िट बुक करने के लिए अभी भरें'), style: Ty.overline.copyWith(color: C.textTertiary)),
              const SizedBox(height: SpiceSpace.s4),
              Text(inr(amt), style: Ty.display.copyWith(fontSize: 52, height: 1.15, color: C.textAmount)),
              Text(amt == 99 ? tr('Ninety-nine rupees', 'निन्यानवे रुपये') : tr('Token amount', 'टोकन राशि'), style: Ty.label.copyWith(color: C.textSecondary)),
            ]),
          ]),
        ),
        CardBox(
          margin: const EdgeInsets.fromLTRB(SpiceSpace.s16, SpiceSpace.s8, SpiceSpace.s16, 0),
          padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s16, vertical: SpiceSpace.s4),
          child: Column(children: [
            KV(tr('Pay today', 'आज भरें'), inr(amt)),
            KV(tr('Pay at verification visit', 'जाँच विज़िट पर भरें'), inr(fee - amt)),
            KV(tr('Total verification fee', 'कुल जाँच फ़ीस'), inr(fee), strong: true, last: true),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(SpiceSpace.s16, SpiceSpace.s12, SpiceSpace.s16, 0),
          child: NoteBox(warn: true, child: Text.rich(TextSpan(children: [
            TextSpan(text: tr('${inr(amt)} is non-refundable. ', '${inr(amt)} वापस नहीं होंगे। '), style: Ty.label.copyWith(color: C.statusPendingText, fontWeight: FontWeight.w800)),
            TextSpan(text: tr('It counts toward your ${inr(fee)} fee and confirms you\'re ready for the shop visit.', 'यह आपकी ${inr(fee)} फ़ीस में जुड़ेगा और बताता है कि आप दुकान विज़िट के लिए तैयार हैं।')),
          ]))),
        ),
        CardBox(
          padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s16, vertical: SpiceSpace.s4),
          child: Column(children: [
            _opt('upi', 'UPI', tr('Pay with any UPI app', 'किसी भी UPI ऐप से भरें')),
            Divider(height: 1, color: C.borderDefault),
            _opt('qr', 'QR', tr('Scan QR from another phone', 'दूसरे फ़ोन से QR स्कैन करें')),
          ]),
        ),
        const SizedBox(height: SpiceSpace.s16),
      ]),
    );
  }

  Widget _opt(String id, String tag, String label) => InkWell(
        onTap: () => setState(() => _via = id),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: SpiceSpace.s12),
          child: Row(children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: C.bgSurfaceAlt, borderRadius: BorderRadius.circular(R.rMd)), child: Center(child: Text(tag, style: Ty.label.copyWith(color: C.textSecondary)))),
            const SizedBox(width: SpiceSpace.s12),
            Expanded(child: Text(label, style: Ty.bodyStrong.copyWith(color: C.textPrimary))),
            Icon(_via == id ? Icons.radio_button_checked : Icons.radio_button_off, color: _via == id ? C.borderFocus : C.borderStrong),
          ]),
        ),
      );
}

/// Application submitted + pick the CPV visit time, on one screen.
class SubmittedScreen extends StatefulWidget {
  const SubmittedScreen({super.key});
  @override
  State<SubmittedScreen> createState() => _SubmittedScreenState();
}

class _SubmittedScreenState extends State<SubmittedScreen> {
  final _picker = VisitPickerController();
  bool _busy = false;

  Future<void> _book() async {
    setState(() => _busy = true);
    await api.bookSlot(_picker.day, _picker.window.id);
    if (!mounted) return;
    lead.slotDay = _picker.day; lead.slotWindow = _picker.window.time; lead.touch();
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AllSetScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final paid = lead.tokenRef != null;
    return ListenableBuilder(
      listenable: _picker,
      builder: (context, _) => PageShell(
        title: '',
        showBack: false,
        dock: PrimaryButton(label: tr('Confirm ${dayLabel(_picker.day)}, ${_picker.window.time.replaceAll(' – ', '–')}', '${dayLabel(_picker.day)}, ${_picker.window.time.replaceAll(' – ', '–')} पक्का करें'), busy: _busy, onTap: _book),
        child: ListView(padding: const EdgeInsets.only(bottom: SpiceSpace.s24), children: [
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            const SizedBox(width: SpiceSpace.s8),
            const SizedBox(width: 150, height: 150, child: FittedBox(child: SuccessBurst(size: 96))),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('Application submitted', 'आवेदन जमा हो गया'), style: Ty.headline.copyWith(color: C.textPrimary)),
              const SizedBox(height: SpiceSpace.s4),
              Text(paid ? tr('${inr(demo.tokenAmount)} received · ${lead.applicationNo ?? ''}', '${inr(demo.tokenAmount)} मिल गए · ${lead.applicationNo ?? ''}') : (lead.applicationNo ?? ''), style: Ty.label.copyWith(color: C.textSecondary)),
            ])),
            const SizedBox(width: SpiceSpace.s16),
          ]),
          CardBox(
            margin: const EdgeInsets.fromLTRB(SpiceSpace.s16, 0, SpiceSpace.s16, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 40, height: 40, decoration: BoxDecoration(gradient: SpiceGradients.agentTicket, borderRadius: BorderRadius.circular(R.rMd)), padding: const EdgeInsets.all(SpiceSpace.s4), child: Image.asset('assets/img/ic_visit.png')),
                const SizedBox(width: SpiceSpace.s12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tr('One last thing', 'बस एक आखिरी काम'), style: Ty.overline.copyWith(color: C.brandPrimary)),
                  Text(tr('When can we visit your shop?', 'हम आपकी दुकान पर कब आएं?'), style: Ty.title.copyWith(color: C.textPrimary)),
                ])),
              ]),
              const SizedBox(height: SpiceSpace.s4),
              Text(tr('Pick a time you\'ll be there. We\'ll call before we come.', 'ऐसा समय चुनें जब आप दुकान पर हों। आने से पहले हम कॉल करेंगे।'), style: Ty.body.copyWith(color: C.textSecondary)),
              const SizedBox(height: SpiceSpace.s16),
              VisitPicker(controller: _picker),
            ]),
          ),
        ]),
      ),
    );
  }
}

class VisitPickerController extends ChangeNotifier {
  VisitPickerController() {
    final n = DateTime.now();
    days = List.generate(5, (i) => DateTime(n.year, n.month, n.day + 1 + i));
  }
  late final List<DateTime> days;
  int dayIdx = 1, winIdx = 1;
  DateTime get day => days[dayIdx];
  VisitWindow get window => visitWindows[winIdx];
  void setDay(int i) { dayIdx = i; notifyListeners(); }
  void setWin(int i) { winIdx = i; notifyListeners(); }
}

class VisitPicker extends StatelessWidget {
  const VisitPicker({super.key, required this.controller});
  final VisitPickerController controller;
  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(tr('DAY', 'दिन'), style: Ty.overline.copyWith(color: C.textTertiary)),
      const SizedBox(height: SpiceSpace.s8),
      Row(children: [
        for (var i = 0; i < c.days.length; i++) Expanded(child: Padding(
          padding: EdgeInsets.only(right: i < c.days.length - 1 ? SpiceSpace.s8 : 0),
          child: _DayChip(day: c.days[i], on: i == c.dayIdx, onTap: () => c.setDay(i)),
        )),
      ]),
      const SizedBox(height: SpiceSpace.s16),
      Text(tr('TIME', 'समय'), style: Ty.overline.copyWith(color: C.textTertiary)),
      const SizedBox(height: SpiceSpace.s8),
      for (var i = 0; i < visitWindows.length; i++) Padding(
        padding: const EdgeInsets.only(bottom: SpiceSpace.s8),
        child: _SlotRow(w: visitWindows[i], on: i == c.winIdx, onTap: () => c.setWin(i)),
      ),
    ]);
  }
}

/// Change the visit time later (from the status or all-set screens).
class SlotPickerScreen extends StatefulWidget {
  const SlotPickerScreen({super.key});
  @override
  State<SlotPickerScreen> createState() => _SlotPickerScreenState();
}

class _SlotPickerScreenState extends State<SlotPickerScreen> {
  final _picker = VisitPickerController();
  bool _busy = false;

  Future<void> _book() async {
    setState(() => _busy = true);
    await api.bookSlot(_picker.day, _picker.window.id);
    if (!mounted) return;
    lead.slotDay = _picker.day; lead.slotWindow = _picker.window.time; lead.touch();
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AllSetScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _picker,
      builder: (context, _) => PageShell(
        title: tr('Change visit time', 'विज़िट का समय बदलें'),
        dock: PrimaryButton(label: tr('Confirm ${dayLabel(_picker.day)}, ${_picker.window.time.replaceAll(' – ', '–')}', '${dayLabel(_picker.day)}, ${_picker.window.time.replaceAll(' – ', '–')} पक्का करें'), busy: _busy, onTap: _book),
        child: ListView(children: [
          Headline(tr('When can we visit your shop?', 'हम आपकी दुकान पर कब आएं?'), sub: tr('Pick a time you\'ll be there. We\'ll call before we come.', 'ऐसा समय चुनें जब आप दुकान पर हों। आने से पहले हम कॉल करेंगे।')),
          CardBox(child: VisitPicker(controller: _picker)),
        ]),
      ),
    );
  }
}

class _BlueHeader extends StatelessWidget {
  const _BlueHeader({required this.pill, required this.title, required this.sub});
  final String pill, title, sub;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(gradient: SpiceGradients.agentHeader, borderRadius: BorderRadius.vertical(bottom: Radius.circular(R.rXxl))),
      child: Stack(children: [
        Positioned(right: -40, top: -40, child: Container(width: 180, height: 180, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.textOnInverse.withValues(alpha: 0.12), width: 2)))),
        Positioned(right: -10, top: -10, child: Container(width: 120, height: 120, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.textOnInverse.withValues(alpha: 0.12), width: 2)))),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s12, SpiceSpace.s16, SpiceSpace.s48),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s12, vertical: SpiceSpace.s4), decoration: BoxDecoration(color: C.textOnInverse.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(R.rPill)), child: Text(pill, style: Ty.label.copyWith(color: C.textOnInverse))),
                const Spacer(),
                const LangPill(dark: true),
              ]),
              const SizedBox(height: SpiceSpace.s12),
              Text(title, style: Ty.headline.copyWith(color: C.textOnInverse)),
              const SizedBox(height: SpiceSpace.s4),
              Text(sub, style: Ty.body.copyWith(color: C.textOnInverse.withValues(alpha: 0.85))),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.day, required this.on, required this.onTap});
  final DateTime day;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = on ? C.textLink : C.textTertiary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(R.rLg),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: SpiceSpace.s8),
        decoration: BoxDecoration(gradient: on ? SpiceGradients.agentTicket : null, color: on ? null : C.bgSurface, borderRadius: BorderRadius.circular(R.rLg), border: Border.all(color: on ? C.borderFocus : C.borderDefault, width: 1.5)),
        child: Column(children: [
          Text(wdShort(day), style: Ty.label.copyWith(color: c)),
          Text('${day.day}', style: Ty.title.copyWith(color: C.textPrimary)),
          Text(monShort(day), style: Ty.label.copyWith(color: c)),
        ]),
      ),
    );
  }
}

class _SlotRow extends StatelessWidget {
  const _SlotRow({required this.w, required this.on, required this.onTap});
  final VisitWindow w;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(R.rLg),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s16, vertical: SpiceSpace.s12),
        decoration: BoxDecoration(gradient: on ? SpiceGradients.agentTicket : null, color: on ? null : C.bgSurface, borderRadius: BorderRadius.circular(R.rLg), border: Border.all(color: on ? C.borderFocus : C.borderDefault, width: 1.5)),
        child: Row(children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: C.bgSurfaceAlt, borderRadius: BorderRadius.circular(R.rMd)), child: Icon(w.icon, color: C.brandPrimary)),
          const SizedBox(width: SpiceSpace.s12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(w.name, style: Ty.bodyStrong.copyWith(color: C.textPrimary)),
            Text(w.time, style: Ty.label.copyWith(color: C.textTertiary)),
          ])),
          Icon(on ? Icons.radio_button_checked : Icons.radio_button_off, color: on ? C.borderFocus : C.borderStrong),
        ]),
      ),
    );
  }
}

/// Status screen after the flow ("CPV pending").
class VisitBookedScreen extends StatelessWidget {
  const VisitBookedScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final d = lead.slotDay ?? DateTime.now().add(const Duration(days: 2));
    return Scaffold(
      backgroundColor: C.bgPage,
      body: Column(children: [
        _BlueHeader(pill: tr('Verification pending', 'जाँच बाकी'), title: tr('Visit booked', 'विज़िट बुक हो गई'), sub: tr('Keep your shop open and PAN, Aadhaar handy.', 'दुकान खुली रखें और PAN, आधार साथ रखें।')),
        Expanded(child: ListView(padding: EdgeInsets.zero, children: [
          Transform.translate(
            offset: const Offset(0, -32),
            child: CardBox(
              gradient: SpiceGradients.agentTicket,
              child: Row(children: [
                Container(
                  width: 64,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(color: C.bgSurface, borderRadius: BorderRadius.circular(R.rLg)),
                  child: Column(children: [
                    Container(width: double.infinity, color: C.brandPrimary, padding: const EdgeInsets.symmetric(vertical: SpiceSpace.s2), child: Text(wdShort(d).toUpperCase(), textAlign: TextAlign.center, style: Ty.label.copyWith(color: C.textOnInverse))),
                    Text('${d.day}', style: Ty.headline.copyWith(color: C.textPrimary)),
                    Text(monShort(d), style: Ty.label.copyWith(color: C.textTertiary)),
                    const SizedBox(height: SpiceSpace.s4),
                  ]),
                ),
                const SizedBox(width: SpiceSpace.s16),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(lead.slotWindow ?? '', style: Ty.title.copyWith(color: C.textPrimary)),
                  Text('${lead.shopNo}, ${lead.shop?.area ?? ''}', style: Ty.label.copyWith(color: C.textSecondary)),
                  const SizedBox(height: SpiceSpace.s8),
                  InkWell(onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const SlotPickerScreen())), child: Text(tr('Change time ›', 'समय बदलें ›'), style: Ty.label.copyWith(color: C.textLink))),
                ])),
              ]),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -16),
            child: CardBox(
              margin: const EdgeInsets.symmetric(horizontal: SpiceSpace.s16),
              child: Column(children: [
                _TimelineItem(state: 2, title: tr('Application submitted', 'आवेदन जमा हुआ'), sub: lead.tokenRef != null ? tr('Today · ${inr(demo.tokenAmount)} paid', 'आज · ${inr(demo.tokenAmount)} भरे') : tr('Today', 'आज')),
                _TimelineItem(state: 1, title: tr('Shop verification visit', 'दुकान जाँच विज़िट'), sub: '${dayLabel(d)} · ${lead.slotWindow ?? ''}'),
                _TimelineItem(state: 0, title: tr('Agent ID created', 'एजेंट ID बनेगी'), sub: tr('Login details by SMS', 'लॉगिन जानकारी SMS से'), last: true),
              ]),
            ),
          ),
        ])),
        SafeArea(top: false, child: Padding(
          padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s8, SpiceSpace.s20, SpiceSpace.s16),
          child: Row(children: [
            Expanded(child: SecondaryButton(label: tr('Call executive', 'एग्ज़िक्यूटिव को कॉल'), onTap: () => toast(context, tr('Calling is not part of this demo', 'कॉल करना इस डेमो में नहीं है')))),
            const SizedBox(width: SpiceSpace.s12),
            Expanded(child: SecondaryButton(label: tr('Start over', 'फिर से शुरू'), onTap: () => Navigator.of(context).popUntil((r) => r.isFirst))),
          ]),
        )),
      ]),
    );
  }
}

class _TimelineItem extends StatefulWidget {
  const _TimelineItem({required this.state, required this.title, required this.sub, this.last = false});
  final int state; // 2 done, 1 live, 0 upcoming
  final String title, sub;
  final bool last;
  @override
  State<_TimelineItem> createState() => _TimelineItemState();
}

class _TimelineItemState extends State<_TimelineItem> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat(reverse: true);
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final done = widget.state == 2, live = widget.state == 1;
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(width: 28, child: Column(children: [
          AnimatedBuilder(
            animation: _c,
            builder: (_, _) => Container(
              width: 20, height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? C.statusSuccessFill : C.bgSurface,
                border: Border.all(color: done ? C.statusSuccessFill : live ? C.brandSecondary : C.borderDefault, width: 2),
                boxShadow: live ? [BoxShadow(color: C.brandSecondary.withValues(alpha: 0.3 * (1 - _c.value)), spreadRadius: 6 * _c.value)] : null,
              ),
              child: done ? Icon(Icons.check_rounded, size: 13, color: C.textOnInverse) : null,
            ),
          ),
          if (!widget.last) Expanded(child: Container(width: 2, color: done ? C.statusSuccessFill : C.borderDefault)),
        ])),
        const SizedBox(width: SpiceSpace.s12),
        Expanded(child: Padding(
          padding: EdgeInsets.only(bottom: widget.last ? 0 : SpiceSpace.s16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.title, style: Ty.bodyStrong.copyWith(color: widget.state == 0 ? C.textSecondary : C.textPrimary)),
            Text(widget.sub, style: Ty.label.copyWith(color: live ? C.textLink : C.textTertiary)),
          ]),
        )),
      ]),
    );
  }
}
