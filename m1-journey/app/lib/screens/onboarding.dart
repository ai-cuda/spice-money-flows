import 'package:flutter/material.dart';
import '../theme/theme.dart';
import '../l10n.dart';
import '../mock/m1_api.dart';
import 'ui.dart';
import 'flow.dart';
import 'settings.dart';

/// Welcome: entry to the demo, with the demo settings one tap away.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: SpiceGradients.agentPage),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(SpiceSpace.s20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const SpiceLogo(height: 48),
                const Spacer(),
                const LangPill(),
                IconButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DemoSettingsScreen())), icon: Icon(Icons.tune_rounded, color: C.textSecondary), tooltip: 'Demo settings'),
              ]),
              const Spacer(),
              const Center(child: ShopIllustration(width: 200)),
              const SizedBox(height: SpiceSpace.s32),
              Text(tr('Apni dukaan ko banaiye banking point', 'अपनी दुकान को बनाइए बैंकिंग पॉइंट'), style: Ty.display.copyWith(color: C.textPrimary)),
              const SizedBox(height: SpiceSpace.s8),
              Text(tr('Become a Spice Money adhikari in a few simple steps.', 'कुछ आसान चरणों में स्पाइस मनी अधिकारी बनें।'), style: Ty.bodyLg.copyWith(color: C.textSecondary)),
              const SizedBox(height: SpiceSpace.s16),
              Wrap(spacing: SpiceSpace.s8, runSpacing: SpiceSpace.s8, children: [
                StatusPill(text: tr('Cash withdrawal', 'नकद निकासी'), tone: Tone.info),
                StatusPill(text: tr('Bill payments', 'बिल भुगतान'), tone: Tone.info),
                StatusPill(text: tr('Money transfer', 'पैसे भेजें'), tone: Tone.info),
              ]),
              const Spacer(),
              PrimaryButton(label: tr('Create new account', 'नया खाता बनाएं'), onTap: () { lead.reset(); Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CreateAccountScreen())); }),
              const SizedBox(height: SpiceSpace.s12),
              Center(child: Text(tr('Demo build · login and backend are simulated', 'डेमो ऐप · लॉगिन और सर्वर नकली हैं'), style: Ty.label.copyWith(color: C.textTertiary))),
            ]),
          ),
        ),
      ),
    );
  }
}

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});
  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _mobile = TextEditingController(text: '98391 47562');
  bool _consent = true, _busy = false;

  bool get _valid => RegExp(r'^[6-9]\d{9}$').hasMatch(_mobile.text.replaceAll(' ', ''));

  Future<void> _send() async {
    if (!_consent) { toast(context, tr('Please accept Terms and Conditions', 'कृपया नियम और शर्तें स्वीकार करें')); return; }
    setState(() => _busy = true);
    await api.sendOtp(_mobile.text);
    if (!mounted) return;
    setState(() => _busy = false);
    lead.mobile = _mobile.text.replaceAll(' ', '');
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OtpScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: tr('Create account', 'खाता बनाएं'),
      dock: PrimaryButton(label: tr('Send OTP', 'OTP भेजें'), busy: _busy, enabled: _valid, onTap: _send),
      child: ListView(children: [
        Headline(tr('Your mobile number', 'आपका मोबाइल नंबर'), sub: tr('We\'ll send a 6-digit OTP to verify it.', 'इसे जाँचने के लिए हम 6 अंकों का OTP भेजेंगे।')),
        Padding(
          padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s20, SpiceSpace.s20, 0),
          child: SpiceField(controller: _mobile, label: tr('Mobile number', 'मोबाइल नंबर'), keyboard: TextInputType.phone, maxLength: 11, onChanged: (_) => setState(() {})),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(SpiceSpace.s12, SpiceSpace.s16, SpiceSpace.s20, 0),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Checkbox(value: _consent, activeColor: C.brandSecondary, onChanged: (v) => setState(() => _consent = v ?? false)),
            Expanded(child: Padding(
              padding: const EdgeInsets.only(top: SpiceSpace.s12),
              child: Text('मैं स्पाइस मनी की शर्तों, CAF की शर्तों, और यहाँ प्रस्तुत किए गए मेरे विवरणों का उपयोग करके CAF बनाए जाने से सहमत हूँ', style: Ty.label.copyWith(color: C.textSecondary, fontWeight: FontWeight.w500)),
            )),
          ]),
        ),
      ]),
    );
  }
}

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

/// Simulates Android's SMS auto-read: the SMS lands, digits fill in one by one,
/// then the CTA fills for 3 seconds and moves on by itself.
class _OtpScreenState extends State<OtpScreen> {
  static const _code = '482916';
  String _otp = '';
  bool _smsShown = false, _auto = false, _busy = false, _cancelled = false;

  @override
  void initState() { super.initState(); _simulateSms(); }

  Future<void> _simulateSms() async {
    await Future.delayed(const Duration(milliseconds: 1300));
    if (!mounted || _cancelled) return;
    setState(() => _smsShown = true);
    await Future.delayed(const Duration(milliseconds: 500));
    for (var i = 1; i <= 6; i++) {
      if (!mounted || _cancelled) return;
      setState(() => _otp = _code.substring(0, i));
      await Future.delayed(const Duration(milliseconds: 90));
    }
    if (mounted && !_cancelled) setState(() => _auto = true);
  }

  @override
  void dispose() { _cancelled = true; super.dispose(); }

  Future<void> _verify() async {
    setState(() { _busy = true; _auto = false; });
    final ok = await api.verifyOtp(_otp);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) { toast(context, tr('Enter the 6-digit OTP', '6 अंकों का OTP डालें')); return; }
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const DistributorScreen()), (r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final m = lead.mobile;
    final shown = m.length == 10 ? '${m.substring(0, 5)} ${m.substring(5)}' : m;
    return PageShell(
      title: tr('Verify mobile', 'मोबाइल जाँचें'),
      dock: _auto
          ? AutoProgressButton(label: tr('Verifying OTP', 'OTP जाँच रहे हैं'), onDone: _verify)
          : PrimaryButton(label: tr('Verify OTP', 'OTP जाँचें'), busy: _busy, enabled: _otp.length == 6, onTap: _verify),
      child: Stack(children: [
        ListView(children: [
          Headline(tr('Enter the OTP', 'OTP डालें'), sub: tr('Sent to +91 $shown', '+91 $shown पर भेजा गया')),
          Padding(
            padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s24, SpiceSpace.s20, 0),
            child: Row(children: [
              for (var i = 0; i < 6; i++) Expanded(child: Padding(
                padding: EdgeInsets.only(right: i < 5 ? SpiceSpace.s8 : 0),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  height: 58,
                  decoration: BoxDecoration(
                    color: C.bgSurface,
                    borderRadius: BorderRadius.circular(R.rMd),
                    border: Border.all(color: i < _otp.length ? C.borderFocus : (i == _otp.length ? C.borderStrong : C.borderDefault), width: 1.5),
                    boxShadow: i < _otp.length ? [BoxShadow(color: C.brandSecondary.withValues(alpha: 0.12), blurRadius: 10, offset: const Offset(0, 4))] : null,
                  ),
                  child: Center(child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                    child: Text(i < _otp.length ? _otp[i] : '', key: ValueKey('$i${i < _otp.length}'), style: Ty.headline.copyWith(color: C.textPrimary)),
                  )),
                ),
              )),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s16, SpiceSpace.s20, 0),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _otp.length == 6
                  ? Row(key: const ValueKey('ok'), children: [Icon(Icons.check_circle_rounded, size: 18, color: C.statusSuccessFill), const SizedBox(width: SpiceSpace.s8), Text(tr('OTP auto-filled from SMS', 'SMS से OTP अपने-आप भर गया'), style: Ty.label.copyWith(color: C.statusSuccessText))])
                  : Row(key: const ValueKey('wait'), children: [SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: C.brandSecondary)), const SizedBox(width: SpiceSpace.s8), Text(tr('Waiting for SMS… we\'ll fill it in for you', 'SMS का इंतज़ार… हम खुद भर देंगे'), style: Ty.label.copyWith(color: C.textSecondary))]),
            ),
          ),
        ]),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutBack,
          top: _smsShown && _otp.length < 6 ? SpiceSpace.s8 : -120,
          left: SpiceSpace.s12, right: SpiceSpace.s12,
          child: Material(
            elevation: 8,
            shadowColor: C.bgInverse.withValues(alpha: 0.3),
            color: C.bgInverse,
            borderRadius: BorderRadius.circular(R.rXl),
            child: Padding(
              padding: const EdgeInsets.all(SpiceSpace.s12),
              child: Row(children: [
                Container(width: 36, height: 36, decoration: BoxDecoration(color: C.textOnInverse.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(R.rMd)), child: Icon(Icons.sms_rounded, size: 18, color: C.textOnInverse)),
                const SizedBox(width: SpiceSpace.s12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Messages · VM-SPICEM', style: Ty.label.copyWith(color: C.textOnInverse.withValues(alpha: 0.7))),
                  Text('$_code is your Spice Money OTP. Do not share it with anyone.', style: Ty.label.copyWith(color: C.textOnInverse)),
                ])),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Distributor, asked BEFORE Shop Location so the cohort is known when the shop step
/// needs it (open question Q1, option A). Yes → enter ID. No → we auto-assign one.
class DistributorScreen extends StatefulWidget {
  const DistributorScreen({super.key});
  @override
  State<DistributorScreen> createState() => _DistributorScreenState();
}

class _DistributorScreenState extends State<DistributorScreen> {
  bool? _knows;
  final _id = TextEditingController();
  bool _busy = false;
  Distributor? _found;
  String? _err;

  String get _notFound => tr('We couldn\'t find this ID. Check it, or choose No and we\'ll assign one.', 'यह ID नहीं मिली। जाँचें, या "नहीं" चुनें — हम खुद असाइन कर देंगे।');

  Future<void> _lookup() async {
    final v = _id.text.trim().toUpperCase();
    setState(() { _found = null; _err = null; });
    if (v.length < 8) return;
    final d = await api.lookupDistributor(v);
    if (!mounted || _id.text.trim().toUpperCase() != v) return;
    setState(() { _found = d; _err = d == null ? _notFound : null; });
  }

  bool get _canGo => _knows == false || (_knows == true && _found != null);

  Future<void> _go() async {
    setState(() => _busy = true);
    if (_knows == true) {
      lead.distributor = _found; lead.knowsDistributor = true; lead.autoAssigned = false;
    } else {
      final d = await api.autoAssignDistributor();
      if (!mounted) return;
      lead.distributor = d; lead.knowsDistributor = false; lead.autoAssigned = true;
    }
    lead.touch();
    setState(() => _busy = false);
    if (!lead.knowsDistributor) {
      await showSpiceSheet(context, (ctx) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: Container(width: 64, height: 64, decoration: const BoxDecoration(shape: BoxShape.circle, gradient: SpiceGradients.agentTicket), child: Icon(Icons.handshake_outlined, size: 32, color: C.brandSecondary))),
        const SizedBox(height: SpiceSpace.s12),
        Text(tr('We\'ve assigned you a distributor', 'हमने आपको एक डिस्ट्रीब्यूटर दे दिया है'), textAlign: TextAlign.center, style: Ty.title.copyWith(color: C.textPrimary)),
        const SizedBox(height: SpiceSpace.s8),
        Text(tr('${lead.distributor!.name}, ${lead.distributor!.city} will help with your shop visit, device and business support.', '${lead.distributor!.name}, ${lead.distributor!.city} आपकी दुकान की जाँच, डिवाइस और बिज़नेस में मदद करेंगे।'), textAlign: TextAlign.center, style: Ty.body.copyWith(color: C.textSecondary)),
        const SizedBox(height: SpiceSpace.s20),
        PrimaryButton(label: tr('Okay', 'ठीक है'), onTap: () => Navigator.of(ctx).pop()),
      ]));
    }
    if (!mounted) return;
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StepsIntroScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: tr('Your distributor', 'आपका डिस्ट्रीब्यूटर'),
      dock: PrimaryButton(label: tr('Continue', 'आगे बढ़ें'), busy: _busy, enabled: _canGo, onTap: _go),
      child: ListView(children: [
        Headline(tr('Do you know a Spice Money distributor?', 'क्या आप किसी स्पाइस मनी डिस्ट्रीब्यूटर को जानते हैं?'), sub: tr('A distributor helps with your shop visit, devices and business support.', 'डिस्ट्रीब्यूटर दुकान की जाँच, डिवाइस और बिज़नेस में मदद करता है।')),
        Padding(
          padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s20, SpiceSpace.s20, 0),
          child: Row(children: [
            Expanded(child: _choice(tr('Yes', 'हाँ'), true, Icons.person_search_rounded)),
            const SizedBox(width: SpiceSpace.s12),
            Expanded(child: _choice(tr('No', 'नहीं'), false, Icons.auto_awesome_rounded)),
          ]),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          child: _knows == true
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s20, SpiceSpace.s20, 0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SpiceField(
                      controller: _id,
                      label: tr('Enter distributor ID', 'डिस्ट्रीब्यूटर ID डालें'),
                      caps: true,
                      maxLength: 8,
                      autofocus: true,
                      onChanged: (_) => _lookup(),
                      trailing: _id.text.isNotEmpty ? IconButton(icon: Icon(Icons.close_rounded, color: C.textTertiary), onPressed: () { _id.clear(); setState(() { _found = null; _err = null; }); }) : null,
                    ),
                    const SizedBox(height: SpiceSpace.s12),
                    if (_found != null)
                      Container(
                        padding: const EdgeInsets.all(SpiceSpace.s12),
                        decoration: BoxDecoration(gradient: SpiceGradients.agentTicket, borderRadius: BorderRadius.circular(R.rLg)),
                        child: Row(children: [
                          Icon(Icons.verified_rounded, color: C.statusSuccessFill),
                          const SizedBox(width: SpiceSpace.s12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(_found!.name, style: Ty.bodyStrong.copyWith(color: C.textPrimary)),
                            Text('${_found!.id} · ${_found!.city}', style: Ty.label.copyWith(color: C.textSecondary)),
                          ])),
                        ]),
                      )
                    else if (_err != null)
                      Text(_err!, style: Ty.label.copyWith(color: C.statusDangerText))
                    else
                      Text(tr('Demo IDs: SMD40217 (62% CPV rejection) · SMD10388 (31%)', 'डेमो ID: SMD40217 (62% CPV रिजेक्शन) · SMD10388 (31%)'), style: Ty.label.copyWith(color: C.textTertiary, fontWeight: FontWeight.w500)),
                  ]),
                )
              : _knows == false
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s20, SpiceSpace.s20, 0),
                      child: NoteBox(child: Text(tr('No problem — we\'ll assign the nearest distributor to your shop.', 'कोई बात नहीं — हम आपकी दुकान के सबसे नज़दीकी डिस्ट्रीब्यूटर को असाइन कर देंगे।'))),
                    )
                  : const SizedBox(width: double.infinity),
        ),
      ]),
    );
  }

  Widget _choice(String label, bool v, IconData icon) {
    final on = _knows == v;
    return InkWell(
      borderRadius: BorderRadius.circular(R.rLg),
      onTap: () => setState(() { _knows = v; if (!v) { _id.clear(); _found = null; _err = null; } }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 72,
        decoration: BoxDecoration(
          gradient: on ? SpiceGradients.agentTicket : null,
          color: on ? null : C.bgSurface,
          borderRadius: BorderRadius.circular(R.rLg),
          border: Border.all(color: on ? C.borderFocus : C.borderDefault, width: 1.5),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: on ? C.brandSecondary : C.textTertiary),
          const SizedBox(width: SpiceSpace.s8),
          Text(label, style: Ty.title.copyWith(color: on ? C.textLink : C.textPrimary)),
        ]),
      ),
    );
  }
}

/// Journey overview as a vertical timeline with illustrated step icons (generated in Figma).
class StepsIntroScreen extends StatelessWidget {
  const StepsIntroScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final steps = <(String, String, String)>[
      (tr('Shop location', 'दुकान की लोकेशन'), tr('Live location + pincode check', 'लाइव लोकेशन + पिनकोड जाँच'), 'ic_shop'),
      (tr('PAN', 'PAN'), tr('Fetched from your mobile number', 'आपके मोबाइल नंबर से मिलेगा'), 'ic_pan'),
      (tr('Aadhaar', 'आधार'), tr('OTP, face or fingerprint', 'OTP, चेहरा या फ़िंगरप्रिंट'), 'ic_aadhaar'),
      (tr('Bank account', 'बैंक खाता'), tr('₹1 refundable check', '₹1 की वापसी योग्य जाँच'), 'ic_bank'),
      if (lead.highRisk) (tr('Visit fee', 'विज़िट फ़ीस'), tr('${inr(demo.tokenAmount)} to book your shop visit', 'दुकान विज़िट बुक करने के लिए ${inr(demo.tokenAmount)}'), 'ic_visit'),
    ];
    return PageShell(
      title: tr('Become an adhikari', 'अधिकारी बनें'),
      dock: PrimaryButton(label: tr('Get started', 'शुरू करें'), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopLocationEntry()))),
      child: ListView(children: [
        Headline(tr('${steps.length} quick steps', '${steps.length} आसान चरण'), sub: tr('Keep your PAN, Aadhaar and bank details handy. Do this from your shop.', 'PAN, आधार और बैंक की जानकारी साथ रखें। यह काम दुकान से करें।')),
        CardBox(
          padding: const EdgeInsets.fromLTRB(SpiceSpace.s16, SpiceSpace.s20, SpiceSpace.s16, SpiceSpace.s8),
          child: Column(children: [
            for (var i = 0; i < steps.length; i++) _TimelineStep(n: i + 1, title: steps[i].$1, sub: steps[i].$2, icon: steps[i].$3, last: i == steps.length - 1, delay: i),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s16, SpiceSpace.s20, SpiceSpace.s16),
          child: Row(children: [Icon(Icons.lock_outline_rounded, size: 16, color: C.statusSuccessText), const SizedBox(width: SpiceSpace.s8), Text(tr('Your details stay 100% safe with us', 'आपकी जानकारी हमारे पास 100% सुरक्षित है'), style: Ty.label.copyWith(color: C.statusSuccessText))]),
        ),
      ]),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({required this.n, required this.title, required this.sub, required this.icon, required this.last, required this.delay});
  final int n, delay;
  final String title, sub, icon;
  final bool last;
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + delay * 110),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: child)),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            width: 64,
            child: Column(children: [
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(gradient: SpiceGradients.agentTicket, borderRadius: BorderRadius.circular(R.rXl)),
                padding: const EdgeInsets.all(SpiceSpace.s8),
                child: Image.asset('assets/img/$icon.png', fit: BoxFit.contain),
              ),
              if (!last) Expanded(child: Padding(
                padding: const EdgeInsets.symmetric(vertical: SpiceSpace.s4),
                child: CustomPaint(painter: _DashPainter(), child: const SizedBox(width: 2)),
              )),
            ]),
          ),
          const SizedBox(width: SpiceSpace.s12),
          Expanded(child: Padding(
            padding: EdgeInsets.only(top: SpiceSpace.s8, bottom: last ? SpiceSpace.s12 : SpiceSpace.s20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('STEP $n', 'चरण $n'), style: Ty.overline.copyWith(color: C.brandPrimary)),
              const SizedBox(height: SpiceSpace.s2),
              Text(title, style: Ty.bodyStrong.copyWith(color: C.textPrimary, fontSize: 16)),
              Text(sub, style: Ty.label.copyWith(color: C.textSecondary, fontWeight: FontWeight.w500)),
            ]),
          )),
        ]),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()..color = C.borderFocus.withValues(alpha: 0.35)..strokeWidth = 2..strokeCap = StrokeCap.round;
    for (double y = 0; y < s.height; y += 8) { canvas.drawLine(Offset(s.width / 2, y), Offset(s.width / 2, (y + 4).clamp(0, s.height)), p); }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
