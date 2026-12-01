import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../theme/theme.dart';
import '../l10n.dart';
import '../mock/m1_api.dart';
import 'ui.dart';
import 'flow.dart';

/// Asks whether the lead is at the shop (live location is mandatory), then shows the shop step.
class ShopLocationEntry extends StatelessWidget {
  const ShopLocationEntry({super.key});
  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: tr('Shop location', 'दुकान की लोकेशन'),
      step: 1, totalSteps: lead.totalSteps, stepLabel: tr('Shop', 'दुकान'), nextLabel: tr('Next: PAN', 'अगला: PAN'),
      dock: Column(mainAxisSize: MainAxisSize.min, children: [
        PrimaryButton(label: tr('Yes, I\'m at my shop', 'हाँ, मैं दुकान पर हूँ'), onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ShopLocationScreen()))),
        const SizedBox(height: SpiceSpace.s12),
        SecondaryButton(label: tr('Not at my shop', 'मैं दुकान पर नहीं हूँ'), onTap: () => showSpiceSheet(context, (ctx) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr('Go to your shop first', 'पहले अपनी दुकान पर जाएं'), style: Ty.title.copyWith(color: C.textPrimary)),
          const SizedBox(height: SpiceSpace.s8),
          Text(tr('We need your live location at the shop. Your progress is saved — continue from here when you reach.', 'हमें दुकान की लाइव लोकेशन चाहिए। आपकी प्रगति सेव है — पहुँचकर यहीं से जारी रखें।'), style: Ty.body.copyWith(color: C.textSecondary)),
          const SizedBox(height: SpiceSpace.s20),
          PrimaryButton(label: tr('Okay', 'ठीक है'), arrow: false, onTap: () => Navigator.of(ctx).pop()),
        ]))),
      ]),
      child: ListView(children: [
        const SizedBox(height: SpiceSpace.s32),
        const Center(child: ShopIllustration(width: 180)),
        Headline(tr('Are you at your shop right now?', 'क्या आप अभी अपनी दुकान पर हैं?'), sub: tr('We check your shop\'s live location and pincode before anything else.', 'सबसे पहले हम आपकी दुकान की लाइव लोकेशन और पिनकोड जाँचते हैं।')),
      ]),
    );
  }
}

class ShopLocationScreen extends StatefulWidget {
  const ShopLocationScreen({super.key});
  @override
  State<ShopLocationScreen> createState() => _ShopLocationScreenState();
}

enum _Chk { checking, ok, no }

class _ShopLocationScreenState extends State<ShopLocationScreen> {
  _Chk _state = _Chk.checking;
  PincodeInfo? _info;
  bool _busy = false;

  @override
  void initState() { super.initState(); _check(demo.gpsPincode); }

  Future<void> _check(String pin) async {
    setState(() => _state = _Chk.checking);
    final info = await api.checkPincode(pin);
    if (!mounted) return;
    setState(() { _info = info; _state = info.serviceable ? _Chk.ok : _Chk.no; });
    if (!info.serviceable) _notServed();
  }

  Future<void> _notServed() async {
    final choice = await showSpiceSheet<String>(context, dismissible: false, (ctx) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(
        height: 150,
        child: Stack(alignment: Alignment.center, children: [
          Container(width: 150, height: 150, decoration: const BoxDecoration(shape: BoxShape.circle, gradient: SpiceGradients.agentBlush)),
          Container(width: 118, height: 118, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.statusDangerText.withValues(alpha: 0.4), width: 2))),
          const ShopIllustration(width: 96),
        ]),
      ),
      const SizedBox(height: SpiceSpace.s8),
      Center(child: StatusPill(text: tr('Pincode ', 'पिनकोड ') + (_info?.pincode ?? ''), tone: Tone.bad)),
      const SizedBox(height: SpiceSpace.s12),
      Text(tr('We\'re not in your area yet', 'हम अभी आपके इलाके में नहीं हैं'), textAlign: TextAlign.center, style: Ty.headline.copyWith(color: C.textPrimary)),
      const SizedBox(height: SpiceSpace.s8),
      Text(tr('Spice Money services aren\'t available at this pincode. Check the pincode, or stop here — no PAN, Aadhaar or bank details needed.', 'इस पिनकोड पर स्पाइस मनी की सेवा नहीं है। पिनकोड जाँचें, या यहीं रुकें — PAN, आधार या बैंक की ज़रूरत नहीं।'), textAlign: TextAlign.center, style: Ty.body.copyWith(color: C.textSecondary)),
      const SizedBox(height: SpiceSpace.s24),
      PrimaryButton(label: tr('Update pincode', 'पिनकोड बदलें'), onTap: () => Navigator.of(ctx).pop('update')),
      const SizedBox(height: SpiceSpace.s12),
      SecondaryButton(label: tr('Exit', 'बाहर निकलें'), onTap: () => Navigator.of(ctx).pop('exit')),
    ]));
    if (!mounted) return;
    if (choice == 'exit') {
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const ExitScreen()), (r) => r.isFirst);
    } else {
      _updatePin();
    }
  }

  Future<void> _updatePin() async {
    final pin = await showSpiceSheet<String>(context, (ctx) => const _UpdatePinSheet());
    if (!mounted || pin == null) { if (mounted && _state == _Chk.no) _notServed(); return; }
    _check(pin);
  }

  Future<void> _confirm() async {
    setState(() => _busy = true);
    await api.submitShop();
    if (!mounted) return;
    setState(() => _busy = false);
    lead.shop = _info; lead.touch();
    afterShop(context);
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;
    return PageShell(
      title: tr('Shop location', 'दुकान की लोकेशन'),
      step: 1, totalSteps: lead.totalSteps, stepLabel: tr('Shop', 'दुकान'), nextLabel: lead.highRisk ? tr('Next: shop photo', 'अगला: दुकान की फ़ोटो') : tr('Next: PAN', 'अगला: PAN'),
      dock: Column(mainAxisSize: MainAxisSize.min, children: [
        PrimaryButton(label: tr('Confirm shop location', 'दुकान की लोकेशन पक्की करें'), busy: _busy, enabled: _state == _Chk.ok, onTap: _confirm),
        const SizedBox(height: SpiceSpace.s8),
        TextButton(onPressed: _updatePin, child: Text(tr('Wrong pincode? Update it', 'गलत पिनकोड? बदलें'), style: Ty.label.copyWith(color: C.textLink))),
      ]),
      child: ListView(children: [
        Padding(padding: const EdgeInsets.fromLTRB(SpiceSpace.s16, SpiceSpace.s16, SpiceSpace.s16, 0), child: MapView(muted: _state == _Chk.no)),
        Transform.translate(
          offset: const Offset(0, -28),
          child: CardBox(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tr('YOUR SHOP', 'आपकी दुकान'), style: Ty.overline.copyWith(color: C.textTertiary)),
                  const SizedBox(height: SpiceSpace.s4),
                  Text(info?.area ?? tr('Finding your address…', 'पता ढूँढ रहे हैं…'), style: Ty.title.copyWith(color: C.textPrimary)),
                  Text(info == null ? ' ' : '${info.district}${info.state.isEmpty ? '' : ', ${info.state}'}', style: Ty.body.copyWith(color: C.textSecondary)),
                ])),
                Icon(Icons.lock_outline_rounded, size: 18, color: C.textTertiary),
              ]),
              const SizedBox(height: SpiceSpace.s12),
              InkWell(
                onTap: _editShopNo,
                borderRadius: BorderRadius.circular(R.rLg),
                child: Container(
                  height: SpiceSize.input,
                  padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s16),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(R.rLg), border: Border.all(color: C.borderDefault, width: 1.5)),
                  child: Row(children: [
                    SizedBox(width: 72, child: Text(tr('Shop no.', 'दुकान नं.'), style: Ty.label.copyWith(color: C.textTertiary))),
                    Expanded(child: Text(lead.shopNo, style: Ty.bodyStrong.copyWith(color: C.textPrimary))),
                    Icon(Icons.edit_outlined, size: 16, color: C.textLink),
                  ]),
                ),
              ),
              const SizedBox(height: SpiceSpace.s12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: switch (_state) {
                  _Chk.checking => Row(key: const ValueKey('c'), children: [SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: C.brandSecondary)), const SizedBox(width: SpiceSpace.s8), Text(tr('Checking service at ${demo.gpsPincode}…', '${demo.gpsPincode} पर सेवा जाँच रहे हैं…'), style: Ty.label.copyWith(color: C.textSecondary))]),
                  _Chk.ok => Row(key: const ValueKey('o'), children: [StatusPill(text: tr('We serve ${info!.pincode}', '${info!.pincode} पर सेवा है'), icon: Icons.check_rounded), const SizedBox(width: SpiceSpace.s8), Text(tr('Checked just now', 'अभी जाँचा गया'), style: Ty.label.copyWith(color: C.textTertiary))]),
                  _Chk.no => StatusPill(key: const ValueKey('n'), text: tr('Not serviceable · ${info!.pincode}', 'सेवा नहीं · ${info!.pincode}'), tone: Tone.bad, icon: Icons.block_rounded),
                },
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Future<void> _editShopNo() async {
    final c = TextEditingController(text: lead.shopNo);
    final v = await showSpiceSheet<String>(context, (ctx) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(tr('Shop number', 'दुकान नंबर'), style: Ty.title.copyWith(color: C.textPrimary)),
      const SizedBox(height: SpiceSpace.s4),
      Text(tr('Only the shop number can be changed. The address comes from your live location.', 'सिर्फ़ दुकान नंबर बदला जा सकता है। पता आपकी लाइव लोकेशन से आता है।'), style: Ty.body.copyWith(color: C.textSecondary)),
      const SizedBox(height: SpiceSpace.s16),
      SpiceField(controller: c, label: tr('Shop / building number', 'दुकान / बिल्डिंग नंबर'), autofocus: true),
      const SizedBox(height: SpiceSpace.s16),
      PrimaryButton(label: tr('Save', 'सेव करें'), arrow: false, onTap: () => Navigator.of(ctx).pop(c.text.trim())),
    ]));
    if (v != null && v.isNotEmpty) setState(() => lead.shopNo = v);
  }
}

class _UpdatePinSheet extends StatefulWidget {
  const _UpdatePinSheet();
  @override
  State<_UpdatePinSheet> createState() => _UpdatePinSheetState();
}

class _UpdatePinSheetState extends State<_UpdatePinSheet> {
  final _c = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final ok = RegExp(r'^[1-9]\d{5}$').hasMatch(_c.text);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(tr('Update shop pincode', 'दुकान का पिनकोड बदलें'), style: Ty.title.copyWith(color: C.textPrimary)),
      const SizedBox(height: SpiceSpace.s4),
      Text(tr('Enter the pincode printed on your shop\'s address.', 'अपनी दुकान के पते वाला पिनकोड डालें।'), style: Ty.body.copyWith(color: C.textSecondary)),
      const SizedBox(height: SpiceSpace.s16),
      SpiceField(controller: _c, label: tr('Pincode', 'पिनकोड'), keyboard: TextInputType.number, maxLength: 6, big: true, autofocus: true, onChanged: (_) => setState(() {})),
      const SizedBox(height: SpiceSpace.s12),
      NoteBox(child: Text(tr('The pincode must match your live shop location. Our team checks it at the visit.', 'पिनकोड आपकी दुकान की लाइव लोकेशन से मेल खाना चाहिए। विज़िट पर हमारी टीम जाँचेगी।'))),
      const SizedBox(height: SpiceSpace.s8),
      Text(tr('Demo: 273001 and 261001 are served; 845401 is not', 'डेमो: 273001 और 261001 पर सेवा है; 845401 पर नहीं'), style: Ty.label.copyWith(color: C.textTertiary, fontWeight: FontWeight.w500)),
      const SizedBox(height: SpiceSpace.s16),
      PrimaryButton(label: tr('Check & continue', 'जाँचें और आगे बढ़ें'), enabled: ok, onTap: () => Navigator.of(context).pop(_c.text)),
    ]);
  }
}

class ExitScreen extends StatelessWidget {
  const ExitScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: '',
      showBack: false,
      dock: PrimaryButton(label: tr('Back to start', 'शुरुआत पर जाएं'), arrow: false, onTap: () => Navigator.of(context).popUntil((r) => r.isFirst)),
      child: ListView(children: [
        const SizedBox(height: SpiceSpace.s48),
        const Center(child: ShopIllustration(width: 200)),
        const SizedBox(height: SpiceSpace.s24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s24),
          child: Column(children: [
            Text(tr('Thanks for your interest', 'रुचि दिखाने के लिए धन्यवाद'), textAlign: TextAlign.center, style: Ty.headline.copyWith(color: C.textPrimary)),
            const SizedBox(height: SpiceSpace.s8),
            Text(tr('We don\'t serve your pincode yet, so we stopped here. None of your PAN, Aadhaar or bank details were asked for.', 'आपके पिनकोड पर अभी सेवा नहीं है, इसलिए हम यहीं रुक गए। आपसे PAN, आधार या बैंक की जानकारी नहीं ली गई।'), textAlign: TextAlign.center, style: Ty.body.copyWith(color: C.textSecondary)),
          ]),
        ),
      ]),
    );
  }
}

/// High-rejection cohort only: live shop-front photo. Opens the real back camera,
/// no gallery option, torch toggle only. Falls back to a bundled photo when no camera exists (tests).
class ShopPhotoCaptureScreen extends StatefulWidget {
  const ShopPhotoCaptureScreen({super.key});
  @override
  State<ShopPhotoCaptureScreen> createState() => _ShopPhotoCaptureScreenState();
}

class _ShopPhotoCaptureScreenState extends State<ShopPhotoCaptureScreen> with WidgetsBindingObserver {
  CameraController? _cam;
  bool _ready = false, _noCamera = false, _denied = false, _torch = false, _flash = false, _shooting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _open();
  }

  Future<void> _open() async {
    setState(() { _denied = false; _ready = false; });
    try {
      final cams = await availableCameras();
      final back = cams.where((c) => c.lensDirection == CameraLensDirection.back).toList();
      if (back.isEmpty && cams.isEmpty) { if (mounted) setState(() => _noCamera = true); return; }
      final c = CameraController(back.isNotEmpty ? back.first : cams.first, ResolutionPreset.high, enableAudio: false);
      await c.initialize();
      await c.setFlashMode(FlashMode.off);
      if (!mounted) { await c.dispose(); return; }
      setState(() { _cam = c; _ready = true; });
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(() { if (e.code.toLowerCase().contains('denied')) { _denied = true; } else { _noCamera = true; } });
    } catch (_) {
      if (mounted) setState(() => _noCamera = true); // e.g. no camera plugin in tests
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = _cam;
    if (c == null || !c.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) { c.dispose(); _cam = null; _ready = false; _torch = false; }
    else if (state == AppLifecycleState.resumed) { _open(); }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cam?.dispose();
    super.dispose();
  }

  Future<void> _toggleTorch() async {
    final c = _cam;
    if (c == null) { setState(() => _torch = !_torch); return; }
    try {
      await c.setFlashMode(_torch ? FlashMode.off : FlashMode.torch);
      setState(() => _torch = !_torch);
    } catch (_) {
      if (mounted) toast(context, tr('Torch isn\'t available on this phone', 'इस फ़ोन में टॉर्च नहीं है'));
    }
  }

  Future<void> _shoot() async {
    if (_shooting) return;
    _shooting = true;
    setState(() => _flash = true);
    String? path;
    try {
      final c = _cam;
      if (c != null && c.value.isInitialized) {
        final f = await c.takePicture();
        path = f.path;
        if (_torch) { await c.setFlashMode(FlashMode.off); }
      } else {
        await Future.delayed(const Duration(milliseconds: 180));
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() { _flash = false; _torch = false; });
    _shooting = false;
    lead.photoPath = path;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ShopPhotoReviewScreen()));
  }

  @override
  Widget build(BuildContext context) {
    Widget viewfinder;
    if (_ready && _cam != null) {
      final ps = _cam!.value.previewSize;
      viewfinder = ps == null
          ? CameraPreview(_cam!)
          : FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: SizedBox(width: ps.height, height: ps.width, child: CameraPreview(_cam!)));
    } else if (_noCamera) {
      viewfinder = Stack(fit: StackFit.expand, children: [
        Image.asset('assets/img/shop_front.jpg', fit: BoxFit.cover),
        Positioned(left: 0, right: 0, bottom: 64, child: Center(child: Text(tr('No camera found · demo photo', 'कैमरा नहीं मिला · डेमो फ़ोटो'), style: Ty.label.copyWith(color: C.textOnInverse)))),
      ]);
    } else if (_denied) {
      viewfinder = Center(child: Padding(
        padding: const EdgeInsets.all(SpiceSpace.s24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.no_photography_outlined, size: 48, color: C.textOnInverse),
          const SizedBox(height: SpiceSpace.s12),
          Text(tr('Allow camera to take your shop photo', 'दुकान की फ़ोटो के लिए कैमरा चालू करने दें'), textAlign: TextAlign.center, style: Ty.title.copyWith(color: C.textOnInverse)),
          const SizedBox(height: SpiceSpace.s16),
          PrimaryButton(label: tr('Try again', 'फिर से कोशिश करें'), arrow: false, onTap: _open),
        ]),
      ));
    } else {
      viewfinder = Center(child: CircularProgressIndicator(color: C.textOnInverse));
    }

    return Scaffold(
      backgroundColor: C.bgInverse,
      body: SafeArea(
        child: Column(children: [
          SizedBox(
            height: 56,
            child: Row(children: [
              const SizedBox(width: SpiceSpace.s16),
              RoundIcon(icon: Icons.close_rounded, dark: true, onTap: () => Navigator.of(context).maybePop()),
              const SizedBox(width: SpiceSpace.s12),
              Expanded(child: Text(tr('Shop photo', 'दुकान की फ़ोटो'), style: Ty.bodyStrong.copyWith(color: C.textOnInverse))),
              Semantics(
                label: _torch ? tr('Torch on', 'टॉर्च चालू') : tr('Torch off', 'टॉर्च बंद'),
                button: true,
                child: Material(
                  color: _torch ? C.accentGold : C.textOnInverse.withValues(alpha: 0.14),
                  shape: const CircleBorder(),
                  child: InkWell(
                    key: const Key('torch'),
                    customBorder: const CircleBorder(),
                    onTap: _toggleTorch,
                    child: SizedBox(width: 44, height: 44, child: Icon(_torch ? Icons.flashlight_on_rounded : Icons.flashlight_off_rounded, color: _torch ? C.textPrimary : C.textOnInverse)),
                  ),
                ),
              ),
              const SizedBox(width: SpiceSpace.s16),
            ]),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(SpiceSpace.s16, SpiceSpace.s4, SpiceSpace.s16, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(R.rCard),
                child: Stack(fit: StackFit.expand, children: [
                  ColoredBox(color: C.bgInverse, child: viewfinder),
                  if (_ready || _noCamera) ...[
                    IgnorePointer(child: CustomPaint(painter: _FramePainter())),
                    Positioned(top: SpiceSpace.s12, left: 0, right: 0, child: Center(child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s12, vertical: SpiceSpace.s4),
                      decoration: BoxDecoration(color: C.bgInverse.withValues(alpha: 0.72), borderRadius: BorderRadius.circular(R.rPill)),
                      child: Text(tr('Fit your full shop front in the frame', 'पूरी दुकान फ़्रेम में लाएं'), style: Ty.label.copyWith(color: C.textOnInverse)),
                    ))),
                    Positioned(bottom: SpiceSpace.s16, left: 0, right: 0, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      for (final t in [tr('Signboard', 'साइनबोर्ड'), tr('Shop open', 'दुकान खुली'), tr('Daylight', 'दिन की रोशनी')]) Padding(padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s4), child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: SpiceSpace.s12, vertical: SpiceSpace.s4),
                        decoration: BoxDecoration(color: C.bgSurface.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(R.rPill)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.check_rounded, size: 14, color: C.statusSuccessFill), const SizedBox(width: SpiceSpace.s4), Text(t, style: Ty.label.copyWith(color: C.textPrimary))]),
                      )),
                    ])),
                  ],
                  IgnorePointer(child: AnimatedOpacity(opacity: _flash ? 1 : 0, duration: const Duration(milliseconds: 120), child: Container(color: C.bgSurface))),
                ]),
              ),
            ),
          ),
          SizedBox(
            height: 124,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              SizedBox(width: 80, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.my_location_rounded, size: 14, color: C.textOnInverse.withValues(alpha: 0.75)), const SizedBox(width: SpiceSpace.s4), Text(tr('GPS on', 'GPS चालू'), style: Ty.label.copyWith(color: C.textOnInverse.withValues(alpha: 0.75)))])),
              GestureDetector(
                key: const Key('shutter'),
                onTap: (_ready || _noCamera) ? _shoot : null,
                child: Container(width: 76, height: 76, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.textOnInverse, width: 4)), child: Center(child: Container(width: 58, height: 58, decoration: BoxDecoration(shape: BoxShape.circle, color: (_ready || _noCamera) ? C.brandPrimary : C.textDisabled)))),
              ),
              SizedBox(width: 80, child: Text(tr('Live photo\nonly', 'सिर्फ़ लाइव\nफ़ोटो'), textAlign: TextAlign.center, style: Ty.label.copyWith(color: C.textOnInverse.withValues(alpha: 0.75)))),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Rounded guide frame with corner brackets.
class _FramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final r = Rect.fromLTRB(24, 48, s.width - 24, s.height - 64);
    final dim = Path()..addRect(Offset.zero & s)..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(22)))..fillType = PathFillType.evenOdd;
    canvas.drawPath(dim, Paint()..color = C.bgInverse.withValues(alpha: 0.35));
    final p = Paint()..color = C.textOnInverse..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round;
    const k = 34.0;
    for (final c in [r.topLeft, r.topRight, r.bottomLeft, r.bottomRight]) {
      final dx = c.dx == r.left ? 1 : -1, dy = c.dy == r.top ? 1 : -1;
      canvas.drawPath(Path()..moveTo(c.dx, c.dy + dy * k)..lineTo(c.dx, c.dy)..lineTo(c.dx + dx * k, c.dy), p);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ShopPhotoReviewScreen extends StatefulWidget {
  const ShopPhotoReviewScreen({super.key});
  @override
  State<ShopPhotoReviewScreen> createState() => _ShopPhotoReviewScreenState();
}

class _ShopPhotoReviewScreenState extends State<ShopPhotoReviewScreen> {
  bool _busy = false;
  final _at = DateTime.now();

  Future<void> _use() async {
    setState(() => _busy = true);
    await api.uploadShopPhoto();
    if (!mounted) return;
    setState(() => _busy = false);
    lead.photoTaken = true; lead.touch();
    afterPhoto(context);
  }

  @override
  Widget build(BuildContext context) {
    final d = _at;
    String two(int v) => v.toString().padLeft(2, '0');
    final h12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final stamp = '${two(d.day)}/${two(d.month)}/${d.year} · $h12:${two(d.minute)} ${d.hour < 12 ? 'AM' : 'PM'} · matches shop pin';
    return PageShell(
      title: tr('Shop photo', 'दुकान की फ़ोटो'),
      step: 1, totalSteps: lead.totalSteps, stepLabel: tr('Shop', 'दुकान'), nextLabel: tr('Next: PAN', 'अगला: PAN'),
      dock: Row(children: [
        Expanded(flex: 10, child: SecondaryButton(label: tr('Retake', 'फिर से लें'), icon: Icons.photo_camera_outlined, onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ShopPhotoCaptureScreen())))),
        const SizedBox(width: SpiceSpace.s12),
        Expanded(flex: 16, child: PrimaryButton(label: tr('Use this photo', 'यही फ़ोटो लें'), busy: _busy, onTap: _use)),
      ]),
      child: ListView(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(SpiceSpace.s16, SpiceSpace.s16, SpiceSpace.s16, 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(R.rCard),
            child: AspectRatio(
              aspectRatio: 0.82,
              child: Stack(fit: StackFit.expand, children: [
                lead.photoPath != null ? Image.file(File(lead.photoPath!), fit: BoxFit.cover) : Image.asset('assets/img/shop_front.jpg', fit: BoxFit.cover),
                Positioned(right: SpiceSpace.s12, top: SpiceSpace.s12, child: StatusPill(text: tr('Clear photo', 'साफ़ फ़ोटो'), icon: Icons.check_rounded)),
                Positioned(left: 0, right: 0, bottom: 0, child: Container(
                  padding: const EdgeInsets.all(SpiceSpace.s16),
                  decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [C.bgInverse.withValues(alpha: 0), C.bgInverse.withValues(alpha: 0.82)])),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [Icon(Icons.my_location_rounded, size: 14, color: C.textOnInverse), const SizedBox(width: SpiceSpace.s8), Text('26.7606° N, 83.3732° E · demo GPS', style: Ty.label.copyWith(color: C.textOnInverse))]),
                    const SizedBox(height: SpiceSpace.s4),
                    Text(stamp, style: Ty.label.copyWith(color: C.textOnInverse.withValues(alpha: 0.85))),
                  ]),
                )),
              ]),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s16, SpiceSpace.s20, 0),
          child: Text(tr('This helps us confirm your shop before the verification visit.', 'इससे जाँच विज़िट से पहले आपकी दुकान पक्की होती है।'), style: Ty.body.copyWith(color: C.textSecondary)),
        ),
        if (lead.photoPath == null) Padding(
          padding: const EdgeInsets.fromLTRB(SpiceSpace.s20, SpiceSpace.s8, SpiceSpace.s20, 0),
          child: Text('Demo photo: Biswarup Ganguly, CC BY 3.0, via Wikimedia Commons', style: Ty.label.copyWith(color: C.textTertiary, fontWeight: FontWeight.w500, fontSize: 10)),
        ),
      ]),
    );
  }
}
