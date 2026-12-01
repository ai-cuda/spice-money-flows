import 'package:flutter/material.dart';
import '../theme/theme.dart';
import '../l10n.dart';

/// Page scaffold: brand page gradient, back button, title, optional step bar, bottom dock.
class PageShell extends StatelessWidget {
  const PageShell({super.key, required this.title, required this.child, this.step, this.totalSteps, this.stepLabel, this.nextLabel, this.dock, this.onBack, this.showBack = true, this.dark = false});
  final String title;
  final Widget child;
  final int? step, totalSteps;
  final String? stepLabel, nextLabel;
  final Widget? dock;
  final VoidCallback? onBack;
  final bool showBack, dark;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? C.textOnInverse : C.textPrimary;
    return Scaffold(
      backgroundColor: dark ? C.bgInverse : C.bgPage,
      body: Container(
        decoration: dark ? null : const BoxDecoration(gradient: SpiceGradients.agentPage),
        child: SafeArea(
          child: Column(children: [
            SizedBox(
              height: 56,
              child: Row(children: [
                const SizedBox(width: SpiceSpace.s16),
                if (showBack) RoundIcon(icon: Icons.arrow_back_rounded, dark: dark, onTap: onBack ?? () => Navigator.of(context).maybePop()),
                const SizedBox(width: SpiceSpace.s12),
                Expanded(child: Text(title, style: Ty.bodyStrong.copyWith(color: fg))),
                LangPill(dark: dark),
                const SizedBox(width: SpiceSpace.s16),
              ]),
            ),
            if (step != null && totalSteps != null) StepBar(step: step!, total: totalSteps!, label: stepLabel ?? '', next: nextLabel),
            Expanded(child: child),
            if (dock != null) Padding(padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s12, SpiceSpace.s20, SpiceSpace.s16), child: dock),
          ]),
        ),
      ),
    );
  }

}

class RoundIcon extends StatelessWidget {
  const RoundIcon({super.key, required this.icon, required this.onTap, this.dark = false});
  final IconData icon;
  final VoidCallback onTap;
  final bool dark;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: dark ? C.textOnInverse.withValues(alpha: 0.14) : C.bgSurface,
      shape: const CircleBorder(),
      elevation: dark ? 0 : 1,
      shadowColor: C.bgInverse.withValues(alpha: 0.2),
      child: InkWell(customBorder: const CircleBorder(), onTap: onTap, child: SizedBox(width: 40, height: 40, child: Icon(icon, size: SpiceSize.iconSm, color: dark ? C.textOnInverse : C.textPrimary))),
    );
  }
}

class StepBar extends StatelessWidget {
  const StepBar({super.key, required this.step, required this.total, required this.label, this.next});
  final int step, total;
  final String label;
  final String? next;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s4, SpiceSpace.s20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(tr('STEP $step OF $total · ${label.toUpperCase()}', 'चरण $step / $total · $label'), style: Ty.overline.copyWith(color: C.textTertiary))),
          if (next != null) Text(next!, style: Ty.label.copyWith(color: C.textSecondary)),
        ]),
        const SizedBox(height: SpiceSpace.s8),
        ClipRRect(
          borderRadius: BorderRadius.circular(R.rPill),
          child: SizedBox(
            height: SpiceSize.progressBar,
            child: Stack(children: [
              Container(color: C.bgSurfaceSunken),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: (step - 0.5) / total),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) => FractionallySizedBox(widthFactor: v, child: Container(decoration: const BoxDecoration(gradient: SpiceGradients.agentProgress))),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onTap, this.busy = false, this.arrow = true, this.enabled = true});
  final String label;
  final VoidCallback? onTap;
  final bool busy, arrow, enabled;
  @override
  Widget build(BuildContext context) {
    final on = enabled && !busy && onTap != null;
    return SizedBox(
      height: SpiceSize.button,
      width: double.infinity,
      child: Material(
        color: enabled ? C.actionPrimaryBg : C.actionDisabledBg,
        borderRadius: BorderRadius.circular(R.rPill),
        elevation: enabled ? 3 : 0,
        shadowColor: C.brandPrimary.withValues(alpha: 0.45),
        child: InkWell(
          borderRadius: BorderRadius.circular(R.rPill),
          onTap: on ? onTap : null,
          child: Center(
            child: busy
                ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.6, color: C.textOnInverse))
                : Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(label, style: Ty.button.copyWith(color: enabled ? C.textOnInverse : C.actionDisabledText)),
                    if (arrow) ...[const SizedBox(width: SpiceSpace.s8), Icon(Icons.arrow_forward_rounded, size: SpiceSize.iconSm, color: enabled ? C.textOnInverse : C.actionDisabledText)],
                  ]),
          ),
        ),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, required this.onTap, this.icon});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: SpiceSize.button,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: C.bgSurface,
          side: BorderSide(color: C.actionSecondaryBorder, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.rPill)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: SpiceSize.iconSm, color: C.actionSecondaryText), const SizedBox(width: SpiceSpace.s8)],
          Text(label, style: Ty.button.copyWith(color: C.actionSecondaryText)),
        ]),
      ),
    );
  }
}

enum Tone { ok, warn, bad, info }

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.text, this.tone = Tone.ok, this.icon});
  final String text;
  final Tone tone;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final bg = switch (tone) { Tone.ok => C.statusSuccessBg, Tone.warn => C.statusPendingBg, Tone.bad => C.statusDangerBg, Tone.info => C.bgSurfaceSunken };
    final fg = switch (tone) { Tone.ok => C.statusSuccessText, Tone.warn => C.statusPendingText, Tone.bad => C.statusDangerTextOnBg, Tone.info => C.textSecondary };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s12, vertical: SpiceSpace.s4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(R.rPill)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: SpiceSpace.s4)],
        Text(text, style: Ty.label.copyWith(color: fg)),
      ]),
    );
  }
}

class CardBox extends StatelessWidget {
  const CardBox({super.key, required this.child, this.padding = const EdgeInsets.all(SpiceSpace.s16), this.gradient, this.margin = const EdgeInsets.fromLTRB(SpiceSpace.s16, SpiceSpace.s16, SpiceSpace.s16, 0)});
  final Widget child;
  final EdgeInsets padding, margin;
  final Gradient? gradient;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? C.bgSurface : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(R.rCard),
        boxShadow: [
          BoxShadow(color: C.bgInverse.withValues(alpha: 0.06), blurRadius: 2, offset: const Offset(0, 1)),
          BoxShadow(color: C.bgInverse.withValues(alpha: 0.08), blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      child: child,
    );
  }
}

class NoteBox extends StatelessWidget {
  const NoteBox({super.key, required this.child, this.warn = false});
  final Widget child;
  final bool warn;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s16, vertical: SpiceSpace.s12),
      decoration: BoxDecoration(color: warn ? C.statusPendingBg : C.statusNoteBg, borderRadius: BorderRadius.circular(R.rLg)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.info_outline_rounded, size: 16, color: warn ? C.statusPendingText : C.textSecondary),
        const SizedBox(width: SpiceSpace.s8),
        Expanded(child: DefaultTextStyle(style: Ty.label.copyWith(color: warn ? C.statusPendingText : C.textSecondary), child: child)),
      ]),
    );
  }
}

class Headline extends StatelessWidget {
  const Headline(this.title, {super.key, this.sub});
  final String title;
  final String? sub;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s20, SpiceSpace.s20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: Ty.headline.copyWith(color: C.textPrimary)),
        if (sub != null) ...[const SizedBox(height: SpiceSpace.s4), Text(sub!, style: Ty.body.copyWith(color: C.textSecondary))],
      ]),
    );
  }
}

class SpiceField extends StatelessWidget {
  const SpiceField({super.key, required this.controller, required this.label, this.keyboard, this.maxLength, this.onChanged, this.big = false, this.trailing, this.autofocus = false, this.caps = false});
  final TextEditingController controller;
  final String label;
  final TextInputType? keyboard;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final bool big, autofocus, caps;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(R.rLg), borderSide: BorderSide(color: C.borderDefault, width: 1.5));
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      maxLength: maxLength,
      autofocus: autofocus,
      onChanged: onChanged,
      textCapitalization: caps ? TextCapitalization.characters : TextCapitalization.none,
      style: (big ? Ty.amount.copyWith(letterSpacing: 6) : Ty.bodyLg).copyWith(color: C.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: Ty.body.copyWith(color: C.textTertiary),
        counterText: '',
        filled: true,
        fillColor: C.bgSurface,
        suffixIcon: trailing == null ? null : Padding(padding: const EdgeInsets.only(right: SpiceSpace.s12), child: trailing),
        suffixIconConstraints: const BoxConstraints(minHeight: 0, minWidth: 0),
        enabledBorder: border,
        focusedBorder: border.copyWith(borderSide: BorderSide(color: C.borderFocus, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s16, vertical: SpiceSpace.s16),
      ),
    );
  }
}

Future<T?> showSpiceSheet<T>(BuildContext context, Widget Function(BuildContext) builder, {bool dismissible = true}) {
  final navBar = MediaQueryData.fromView(View.of(context)).viewPadding.bottom;
  return showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    isDismissible: dismissible,
    enableDrag: dismissible,
    barrierColor: C.bgInverse.withValues(alpha: 0.45),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(R.rSheet))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s12, SpiceSpace.s20, SpiceSpace.s24 + navBar + MediaQuery.of(ctx).viewInsets.bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: C.borderDefault, borderRadius: BorderRadius.circular(R.rPill)))),
        const SizedBox(height: SpiceSpace.s16),
        builder(ctx),
      ]),
    ),
  );
}

void toast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));
}

// ───────── Illustrations (original CustomPaint) ─────────

/// Stylised street map with an optional pulsing pin.
class MapView extends StatefulWidget {
  const MapView({super.key, this.height = 260, this.showPin = true, this.muted = false});
  final double height;
  final bool showPin, muted;
  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(R.rCard),
      child: SizedBox(
        height: widget.height,
        child: Stack(fit: StackFit.expand, children: [
          ColorFiltered(
            colorFilter: widget.muted ? const ColorFilter.matrix(<double>[0.5,0.4,0.1,0,0, 0.3,0.6,0.1,0,0, 0.3,0.4,0.3,0,0, 0,0,0,0.7,0]) : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
            child: CustomPaint(painter: _MapPainter()),
          ),
          if (widget.showPin)
            Center(
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, _) => Stack(alignment: Alignment.center, children: [
                  Container(width: 40 + 60 * _c.value, height: 40 + 60 * _c.value, decoration: BoxDecoration(shape: BoxShape.circle, color: C.brandSecondary.withValues(alpha: 0.22 * (1 - _c.value)))),
                  Transform.translate(offset: const Offset(0, -18), child: Icon(Icons.location_on, size: 48, color: C.brandSecondary)),
                ]),
              ),
            ),
          if (widget.showPin)
            Positioned(
              left: SpiceSpace.s12, top: SpiceSpace.s12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s12, vertical: SpiceSpace.s4),
                decoration: BoxDecoration(color: C.bgInverse, borderRadius: BorderRadius.circular(R.rPill)),
                child: Row(children: [Icon(Icons.my_location_rounded, size: 14, color: C.textOnInverse), const SizedBox(width: SpiceSpace.s4), Text(tr('Live GPS · ±8 m', 'लाइव GPS · ±8 मी'), style: Ty.label.copyWith(color: C.textOnInverse))]),
              ),
            ),
        ]),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint();
    canvas.drawRect(Offset.zero & s, p..color = C.statusNoteBg);
    p.color = C.statusSuccessBg;
    final park = Path()..moveTo(0, s.height * .72)..cubicTo(s.width * .3, s.height * .62, s.width * .5, s.height * .82, s.width * .65, s.height * .7)..cubicTo(s.width * .8, s.height * .62, s.width, s.height * .64, s.width, s.height * .64)..lineTo(s.width, s.height)..lineTo(0, s.height)..close();
    canvas.drawPath(park, p);
    p.color = C.bgSurfaceSunken;
    for (final r in [Rect.fromLTWH(s.width * .05, s.height * .06, s.width * .2, s.height * .2), Rect.fromLTWH(s.width * .32, s.height * .08, s.width * .16, s.height * .17), Rect.fromLTWH(s.width * .6, s.height * .05, s.width * .3, s.height * .24), Rect.fromLTWH(s.width * .07, s.height * .4, s.width * .17, s.height * .18), Rect.fromLTWH(s.width * .66, s.height * .4, s.width * .27, s.height * .17)]) {
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(6)), p);
    }
    final road = Paint()..color = C.bgSurface..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, s.height * .33), Offset(s.width, s.height * .33), road..strokeWidth = 14);
    canvas.drawLine(Offset(0, s.height * .33), Offset(s.width, s.height * .33), Paint()..color = C.accentGold..strokeWidth = 4);
    canvas.drawLine(Offset(s.width * .53, 0), Offset(s.width * .53, s.height), road..strokeWidth = 12);
    canvas.drawPath(Path()..moveTo(s.width * .29, s.height * .33)..cubicTo(s.width * .31, s.height * .55, s.width * .26, s.height * .7, s.width * .14, s.height), road..strokeWidth = 8);
    canvas.drawLine(Offset(s.width * .53, s.height * .63), Offset(s.width, s.height * .63), road..strokeWidth = 8);
    canvas.drawPath(Path()..moveTo(s.width * .8, 0)..cubicTo(s.width * .84, s.height * .2, s.width * .87, s.height * .23, s.width, s.height * .26), Paint()..color = C.statusSuccessBg..style = PaintingStyle.stroke..strokeWidth = 10);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Little shop with an awning (brand-orange) — used on empty / exit / visit states.
class ShopIllustration extends StatelessWidget {
  const ShopIllustration({super.key, this.width = 120});
  final double width;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(width, width * .75), painter: _ShopPainter());
}

class _ShopPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 160;
    canvas.save();
    canvas.scale(k);
    final ink = Paint()..color = C.textPrimary..style = PaintingStyle.stroke..strokeWidth = 2.5..strokeJoin = StrokeJoin.round;
    void both(Path path, Color fill) { canvas.drawPath(path, Paint()..color = fill); canvas.drawPath(path, ink); }
    both(Path()..addRRect(RRect.fromLTRBR(22, 44, 138, 110, const Radius.circular(6))), C.bgSurface);
    both(Path()..moveTo(14, 44)..lineTo(28, 18)..lineTo(132, 18)..lineTo(146, 44)..close(), C.brandPrimary);
    final scallop = Path()..moveTo(14, 44);
    for (var i = 0; i < 7; i++) { final x = 14 + i * 18.86; scallop.quadraticBezierTo(x + 9.43, 56, x + 18.86, 44); }
    scallop.close();
    both(scallop, C.statusPendingBg);
    both(Path()..addRRect(RRect.fromLTRBR(36, 64, 76, 110, const Radius.circular(3))), C.borderDefault);
    both(Path()..addRRect(RRect.fromLTRBR(88, 64, 124, 90, const Radius.circular(3))), C.accentGold);
    canvas.drawRRect(RRect.fromLTRBR(52, 24, 108, 36, const Radius.circular(3)), Paint()..color = C.bgSurface);
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Self-drawing tick in a green disc with a soft halo — the success moment.
class SuccessBurst extends StatelessWidget {
  const SuccessBurst({super.key, this.size = 110});
  final double size;
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutBack,
      builder: (_, v, _) => SizedBox(
        width: size * 2.4, height: size * 2.4,
        child: Stack(alignment: Alignment.center, children: [
          Container(width: size * 2.3 * v.clamp(0, 1), height: size * 2.3 * v.clamp(0, 1), decoration: BoxDecoration(shape: BoxShape.circle, color: C.statusSuccessBg.withValues(alpha: 0.6))),
          Container(width: size * 1.7 * v.clamp(0, 1), height: size * 1.7 * v.clamp(0, 1), decoration: BoxDecoration(shape: BoxShape.circle, color: C.statusSuccessBg)),
          Transform.scale(scale: v, child: Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: C.statusSuccessFill), child: Icon(Icons.check_rounded, size: size * .55, color: C.textOnInverse))),
          for (final d in const [(-0.34, -0.3, 0), (0.32, -0.18, 1), (-0.2, 0.33, 2), (0.26, 0.3, 0)])
            Align(alignment: Alignment(d.$1 * 2 * v, d.$2 * 2 * v), child: Container(width: 9, height: 9, decoration: BoxDecoration(shape: d.$3 == 0 ? BoxShape.circle : BoxShape.rectangle, color: [C.accentGold, C.brandPrimary, C.brandSecondary][d.$3]))),
        ]),
      ),
    );
  }
}

class KV extends StatelessWidget {
  const KV(this.k, this.v, {super.key, this.strong = false, this.last = false});
  final String k, v;
  final bool strong, last;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: SpiceSpace.s12),
      decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: C.borderDefault))),
      child: Row(children: [
        Expanded(child: Text(k, style: (strong ? Ty.bodyStrong : Ty.body).copyWith(color: strong ? C.textPrimary : C.textSecondary))),
        Text(v, style: (strong ? Ty.amountSm : Ty.bodyStrong).copyWith(color: C.textPrimary)),
      ]),
    );
  }
}

/// Primary CTA that fills from left to right over [duration] and then fires [onDone] by itself.
/// The user can tap it to go immediately.
class AutoProgressButton extends StatefulWidget {
  const AutoProgressButton({super.key, required this.label, required this.onDone, this.duration = const Duration(seconds: 3), this.running = true});
  final String label;
  final VoidCallback onDone;
  final Duration duration;
  final bool running;
  @override
  State<AutoProgressButton> createState() => _AutoProgressButtonState();
}

class _AutoProgressButtonState extends State<AutoProgressButton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);
  bool _fired = false;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) { if (s == AnimationStatus.completed) _fire(); });
    if (widget.running) _c.forward();
  }

  @override
  void didUpdateWidget(covariant AutoProgressButton old) {
    super.didUpdateWidget(old);
    if (widget.running && !old.running) _c.forward(from: 0);
  }

  void _fire() { if (_fired) return; _fired = true; widget.onDone(); }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: SpiceSize.button,
      width: double.infinity,
      child: Material(
        color: C.actionPrimaryBg.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(R.rPill),
        clipBehavior: Clip.antiAlias,
        elevation: 3,
        shadowColor: C.brandPrimary.withValues(alpha: 0.45),
        child: InkWell(
          onTap: widget.running ? _fire : null,
          child: Stack(children: [
            AnimatedBuilder(
              animation: _c,
              builder: (_, _) => FractionallySizedBox(widthFactor: _c.value, child: Container(color: C.actionPrimaryBg)),
            ),
            Center(child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(widget.label, style: Ty.button.copyWith(color: C.textOnInverse)),
              const SizedBox(width: SpiceSpace.s8),
              Icon(Icons.arrow_forward_rounded, size: SpiceSize.iconSm, color: C.textOnInverse),
            ])),
          ]),
        ),
      ),
    );
  }
}

/// Brand lockup (Spice Money's own logo asset, from the Michael skill's brand files).
class SpiceLogo extends StatelessWidget {
  const SpiceLogo({super.key, this.height = 44});
  final double height;
  @override
  Widget build(BuildContext context) => Image.asset('assets/img/spice_money_logo.png', height: height, filterQuality: FilterQuality.high);
}

/// Decorative, non-scannable QR-like grid.
class FakeQr extends StatelessWidget {
  const FakeQr({super.key, this.size = 200});
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _QrPainter());
}

class _QrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    const n = 25;
    final cell = s.width / n;
    final p = Paint()..color = C.textPrimary;
    canvas.drawRect(Offset.zero & s, Paint()..color = C.bgSurface);
    var seed = 7;
    bool rnd() { seed = (seed * 1103515245 + 12345) & 0x7fffffff; return seed % 100 < 46; }
    bool inFinder(int x, int y) => (x < 8 && y < 8) || (x > n - 9 && y < 8) || (x < 8 && y > n - 9);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (inFinder(x, y)) continue;
        if (x > 9 && x < 15 && y > 9 && y < 15) continue; // centre logo hole
        if (rnd()) canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x * cell, y * cell, cell, cell), Radius.circular(cell * .25)), p);
      }
    }
    void finder(double ox, double oy) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(ox, oy, cell * 7, cell * 7), Radius.circular(cell * 1.5)), p);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(ox + cell, oy + cell, cell * 5, cell * 5), Radius.circular(cell)), Paint()..color = C.bgSurface);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(ox + cell * 2, oy + cell * 2, cell * 3, cell * 3), Radius.circular(cell * .7)), p);
    }
    finder(0, 0); finder(s.width - cell * 7, 0); finder(0, s.height - cell * 7);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cell * 10.5, cell * 10.5, cell * 4, cell * 4), Radius.circular(cell)), Paint()..color = C.brandPrimary);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


/// Language switch, top right on every screen: shows the language you'd switch TO.
class LangPill extends StatelessWidget {
  const LangPill({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) {
    final fg = dark ? C.textOnInverse : C.textLink;
    return Semantics(
      button: true,
      label: hindi.value ? 'Switch to English' : 'हिंदी में बदलें',
      child: InkWell(
        key: const Key('lang'),
        borderRadius: BorderRadius.circular(R.rPill),
        onTap: toggleLanguage,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s12),
          decoration: BoxDecoration(
            color: dark ? C.textOnInverse.withValues(alpha: 0.14) : C.bgSurface,
            borderRadius: BorderRadius.circular(R.rPill),
            border: Border.all(color: dark ? C.textOnInverse.withValues(alpha: 0.3) : C.borderDefault),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.translate_rounded, size: 16, color: fg),
            const SizedBox(width: SpiceSpace.s4),
            Text(hindi.value ? 'EN' : 'हिं', style: Ty.label.copyWith(color: fg, fontSize: 13)),
          ]),
        ),
      ),
    );
  }
}
