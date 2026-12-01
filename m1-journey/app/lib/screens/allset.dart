import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/theme.dart';
import '../l10n.dart';
import '../mock/m1_api.dart';
import 'ui.dart';
import 'cpv.dart';

List<String> get _wdFull => hindi.value ? const ['सोमवार', 'मंगलवार', 'बुधवार', 'गुरुवार', 'शुक्रवार', 'शनिवार', 'रविवार'] : const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

/// The finish line: every step is done. Celebrate, then tell them exactly what the visit looks like.
class AllSetScreen extends StatefulWidget {
  const AllSetScreen({super.key});
  @override
  State<AllSetScreen> createState() => _AllSetScreenState();
}

class _AllSetScreenState extends State<AllSetScreen> with TickerProviderStateMixin {
  late final AnimationController _confetti = AnimationController(vsync: this, duration: const Duration(milliseconds: 4200));
  late final AnimationController _rays = AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();
  late final AnimationController _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) { _confetti.value = 1; _rays.stop(); _in.value = 1; } else if (!_confetti.isAnimating && _confetti.value == 0) { _confetti.forward(); }
  }

  @override
  void dispose() { _confetti.dispose(); _rays.dispose(); _in.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final d = lead.slotDay ?? DateTime.now().add(const Duration(days: 2));
    final win = lead.slotWindow ?? '12 PM – 4 PM';
    final dist = lead.distributor;
    final mobile = lead.mobile.length == 10 ? '+91 ${lead.mobile.substring(0, 5)} ${lead.mobile.substring(5)}' : 'your number';
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: C.bgPage,
        body: Stack(children: [
          // Hero ground
          Positioned(top: 0, left: 0, right: 0, height: 430, child: Container(decoration: BoxDecoration(gradient: SpiceGradients.agentDusk, borderRadius: BorderRadius.vertical(bottom: Radius.circular(R.rXxl))))),
          Positioned(top: 0, left: 0, right: 0, height: 430, child: ClipRRect(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(R.rXxl)),
            child: AnimatedBuilder(animation: _rays, builder: (_, _) => CustomPaint(painter: _RaysPainter(_rays.value))),
          )),
          SafeArea(
            child: ListView(padding: const EdgeInsets.only(bottom: 150), children: [
              const SizedBox(height: SpiceSpace.s8),
              Padding(padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s16), child: Row(children: [const SizedBox(width: 72), const Spacer(), const SpiceLogo(height: 36), const Spacer(), const SizedBox(width: 72, child: Align(alignment: Alignment.centerRight, child: LangPill()))])),
              AnimatedBuilder(
                animation: _in,
                builder: (_, _) {
                  final v = Curves.easeOutBack.transform(_in.value.clamp(0.0, 1.0));
                  return Column(children: [
                    SizedBox(
                      height: 240,
                      child: Stack(alignment: Alignment.bottomCenter, clipBehavior: Clip.none, children: [
                        Positioned(bottom: 0, child: Container(width: 240 * v, height: 240 * v, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [C.bgSurface.withValues(alpha: 0.95), C.bgSurface.withValues(alpha: 0)])))),
                        Transform.translate(offset: Offset(0, 30 * (1 - v)), child: Opacity(opacity: _in.value, child: Image.asset('assets/img/verification_agent.png', height: 236, fit: BoxFit.contain))),
                      ]),
                    ),
                    const SizedBox(height: SpiceSpace.s12),
                    // Status pills sit below the art so they never cover the person, badge or shop.
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      _FloatBadge(icon: Icons.assignment_turned_in_rounded, text: tr('Application done', 'आवेदन पूरा'), t: v),
                      const SizedBox(width: SpiceSpace.s8),
                      _FloatBadge(icon: Icons.event_available_rounded, text: tr('Visit booked', 'विज़िट बुक'), t: v),
                    ]),
                    const SizedBox(height: SpiceSpace.s16),
                  ]);
                },
              ),
              Transform.translate(
                offset: Offset.zero,
                child: CardBox(
                  child: Column(children: [
                    Text(tr('You\'re all set!', 'सब हो गया!'), textAlign: TextAlign.center, style: Ty.display.copyWith(color: C.textPrimary)),
                    const SizedBox(height: SpiceSpace.s4),
                    Text(tr('Ab aaram kijiye — baaki kaam humara.', 'अब आराम कीजिए — बाकी काम हमारा।'), textAlign: TextAlign.center, style: Ty.bodyLg.copyWith(color: C.brandSecondary, fontWeight: FontWeight.w700)),
                    const SizedBox(height: SpiceSpace.s4),
                    Text(tr('Sit back and relax while we get to work on your account.', 'आप निश्चिंत रहें, आपके खाते पर अब हम काम करेंगे।'), textAlign: TextAlign.center, style: Ty.body.copyWith(color: C.textSecondary)),
                  ]),
                ),
              ),
              // Visit ticket
              Container(
                margin: const EdgeInsets.fromLTRB(SpiceSpace.s16, 0, SpiceSpace.s16, 0),
                decoration: BoxDecoration(gradient: SpiceGradients.agentTicket, borderRadius: BorderRadius.circular(R.rCard), boxShadow: [BoxShadow(color: C.bgInverse.withValues(alpha: 0.08), blurRadius: 24, offset: const Offset(0, 8))]),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(
                    padding: const EdgeInsets.all(SpiceSpace.s16),
                    child: Row(children: [
                      Container(
                        width: 68, clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(color: C.bgSurface, borderRadius: BorderRadius.circular(R.rLg), boxShadow: [BoxShadow(color: C.bgInverse.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 3))]),
                        child: Column(children: [
                          Container(width: double.infinity, color: C.brandPrimary, padding: const EdgeInsets.symmetric(vertical: SpiceSpace.s2), child: Text(wdShort(d).toUpperCase(), textAlign: TextAlign.center, style: Ty.label.copyWith(color: C.textOnInverse))),
                          Text('${d.day}', style: Ty.headline.copyWith(color: C.textPrimary)),
                          Text(monShort(d), style: Ty.label.copyWith(color: C.textTertiary)),
                          const SizedBox(height: SpiceSpace.s4),
                        ]),
                      ),
                      const SizedBox(width: SpiceSpace.s16),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(tr('SHOP VERIFICATION VISIT', 'दुकान जाँच विज़िट'), style: Ty.overline.copyWith(color: C.textTertiary)),
                        const SizedBox(height: SpiceSpace.s2),
                        Text('${_wdFull[d.weekday - 1]}, $win', style: Ty.title.copyWith(color: C.textPrimary)),
                        Text('${lead.shopNo}, ${lead.shop?.area ?? ''}', style: Ty.label.copyWith(color: C.textSecondary)),
                      ])),
                    ]),
                  ),
                  Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: SpiceSpace.s16), color: C.borderDefault),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(SpiceSpace.s16, SpiceSpace.s8, SpiceSpace.s16, SpiceSpace.s12),
                    child: Column(children: [
                      _VisitRow(icon: Icons.phone_in_talk_rounded, title: tr('We\'ll call before we come', 'आने से पहले कॉल करेंगे'), sub: tr('On $mobile, on the day of the visit', 'विज़िट वाले दिन $mobile पर')),
                      _VisitRow(icon: Icons.badge_rounded, title: tr('Who visits', 'कौन आएगा'), sub: dist != null ? tr('A Spice Money executive or ${dist.name}, carrying an ID card', 'स्पाइस मनी एग्ज़िक्यूटिव या ${dist.name}, ID कार्ड के साथ') : tr('A Spice Money executive, carrying an ID card', 'स्पाइस मनी एग्ज़िक्यूटिव, ID कार्ड के साथ')),
                      _VisitRow(icon: Icons.fact_check_rounded, title: tr('What they check', 'क्या जाँचेंगे'), sub: tr('Your shop & signboard, original PAN and Aadhaar, and a photo of you at the shop', 'दुकान और साइनबोर्ड, असली PAN और आधार, और दुकान पर आपकी फ़ोटो')),
                      if (lead.tokenRef != null) _VisitRow(icon: Icons.currency_rupee_rounded, title: tr('Keep ${inr(demo.cpvFee - demo.tokenAmount)} ready', '${inr(demo.cpvFee - demo.tokenAmount)} तैयार रखें'), sub: tr('Balance of your ${inr(demo.cpvFee)} verification fee', 'आपकी ${inr(demo.cpvFee)} जाँच फ़ीस का बाकी हिस्सा')),
                      _VisitRow(icon: Icons.sms_rounded, title: tr('Then you\'re live', 'फिर आप लाइव'), sub: tr('Once approved, your login details come by SMS', 'मंज़ूरी के बाद लॉगिन जानकारी SMS से आएगी'), last: true),
                    ]),
                  ),
                ]),
              ),
            ]),
          ),
          // Confetti on top
          IgnorePointer(child: AnimatedBuilder(animation: _confetti, builder: (_, _) => CustomPaint(size: Size.infinite, painter: _ConfettiPainter(_confetti.value)))),
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s16, SpiceSpace.s20, SpiceSpace.s16 + MediaQuery.of(context).padding.bottom),
              decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [C.bgPage.withValues(alpha: 0), C.bgPage, C.bgPage], stops: const [0, 0.3, 1])),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                PrimaryButton(label: tr('Done', 'हो गया'), onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const VisitBookedScreen()))),
                const SizedBox(height: SpiceSpace.s4),
                TextButton(onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const SlotPickerScreen())), child: Text(tr('Change visit time', 'विज़िट का समय बदलें'), style: Ty.label.copyWith(color: C.textLink))),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _FloatBadge extends StatelessWidget {
  const _FloatBadge({required this.icon, required this.text, required this.t});
  final IconData icon;
  final String text;
  final double t;
  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: t.clamp(0.0, 1.2),
      child: Container(
        padding: const EdgeInsets.fromLTRB(SpiceSpace.s4, SpiceSpace.s4, SpiceSpace.s12, SpiceSpace.s4),
        decoration: BoxDecoration(color: C.bgSurface, borderRadius: BorderRadius.circular(R.rPill), boxShadow: [BoxShadow(color: C.bgInverse.withValues(alpha: 0.14), blurRadius: 14, offset: const Offset(0, 6))]),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 26, height: 26, decoration: BoxDecoration(shape: BoxShape.circle, color: C.statusSuccessFill), child: Icon(icon, size: 15, color: C.textOnInverse)),
          const SizedBox(width: SpiceSpace.s8),
          Text(text, style: Ty.label.copyWith(color: C.textPrimary)),
        ]),
      ),
    );
  }
}

class _VisitRow extends StatelessWidget {
  const _VisitRow({required this.icon, required this.title, required this.sub, this.last = false});
  final IconData icon;
  final String title, sub;
  final bool last;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: SpiceSpace.s8, bottom: last ? 0 : SpiceSpace.s4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: C.bgSurface, borderRadius: BorderRadius.circular(R.rMd)), child: Icon(icon, size: 18, color: C.brandSecondary)),
        const SizedBox(width: SpiceSpace.s12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Ty.bodyStrong.copyWith(color: C.textPrimary)),
          Text(sub, style: Ty.label.copyWith(color: C.textSecondary, fontWeight: FontWeight.w500)),
        ])),
      ]),
    );
  }
}

class _RaysPainter extends CustomPainter {
  _RaysPainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size s) {
    final c = Offset(s.width / 2, s.height * 0.52);
    final p = Paint()..color = C.bgSurface.withValues(alpha: 0.18);
    const n = 14;
    for (var i = 0; i < n; i++) {
      final a = (i / n) * 2 * math.pi + t * 2 * math.pi;
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + math.cos(a - 0.08) * 600, c.dy + math.sin(a - 0.08) * 600)
        ..lineTo(c.dx + math.cos(a + 0.08) * 600, c.dy + math.sin(a + 0.08) * 600)
        ..close();
      canvas.drawPath(path, p);
    }
  }
  @override
  bool shouldRepaint(covariant _RaysPainter old) => old.t != t;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t);
  final double t;
  static final _rnd = math.Random(11);
  static final _bits = List.generate(70, (i) => (_rnd.nextDouble(), _rnd.nextDouble() * 0.35, 0.6 + _rnd.nextDouble() * 0.8, _rnd.nextDouble() * math.pi * 2, _rnd.nextInt(4), _rnd.nextBool()));
  @override
  void paint(Canvas canvas, Size s) {
    if (t <= 0 || t >= 1) return;
    final colors = [C.brandPrimary, C.brandSecondary, C.accentGold, C.statusSuccessFill];
    for (final b in _bits) {
      final local = ((t - b.$2) / (1 - b.$2)).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final y = -20 + local * b.$3 * (s.height + 40);
      final x = b.$1 * s.width + math.sin(local * 8 + b.$4) * 18;
      final fade = local > 0.8 ? (1 - local) / 0.2 : 1.0;
      final p = Paint()..color = colors[b.$5].withValues(alpha: fade);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(b.$4 + local * 10);
      if (b.$6) { canvas.drawRect(const Rect.fromLTWH(-4, -2, 8, 4), p); } else { canvas.drawCircle(Offset.zero, 3.5, p); }
      canvas.restore();
    }
  }
  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}
