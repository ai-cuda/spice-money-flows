import 'package:flutter/material.dart';
import '../theme/theme.dart';
import '../mock/m1_api.dart';
import 'ui.dart';

/// Demo-only panel: switch cohort rules, pincode and payment outcome without a backend.
class DemoSettingsScreen extends StatelessWidget {
  const DemoSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: demo,
      builder: (context, _) => PageShell(
        title: 'Demo settings',
        child: ListView(padding: const EdgeInsets.only(bottom: SpiceSpace.s32), children: [
          CardBox(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('COHORT RULE', style: Ty.overline.copyWith(color: C.textTertiary)),
            const SizedBox(height: SpiceSpace.s8),
            Text('Extra steps apply above ${demo.thresholdPct}% CPV rejection', style: Ty.bodyStrong.copyWith(color: C.textPrimary)),
            Slider(value: demo.thresholdPct.toDouble(), min: 20, max: 80, divisions: 12, activeColor: C.brandSecondary, label: '${demo.thresholdPct}%', onChanged: (v) => demo.update((c) => c.thresholdPct = v.round())),
            Text('Demo distributors: SMD40217 at 62%, SMD10388 at 31%', style: Ty.label.copyWith(color: C.textTertiary, fontWeight: FontWeight.w500)),
            const SizedBox(height: SpiceSpace.s8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: demo.autoAssignedIsHighRisk,
              activeThumbColor: C.brandSecondary,
              title: Text('Auto-assigned distributor is high-rejection', style: Ty.body.copyWith(color: C.textPrimary)),
              onChanged: (v) => demo.update((c) => c.autoAssignedIsHighRisk = v),
            ),
          ])),
          CardBox(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('TOKEN', style: Ty.overline.copyWith(color: C.textTertiary)),
            const SizedBox(height: SpiceSpace.s8),
            Wrap(spacing: SpiceSpace.s8, children: [
              for (final a in const [49, 99, 149]) ChoiceChip(label: Text(inr(a)), selected: demo.tokenAmount == a, onSelected: (_) => demo.update((c) => c.tokenAmount = a)),
            ]),
            const SizedBox(height: SpiceSpace.s8),
            Text('Total CPV fee stays ${inr(demo.cpvFee)}', style: Ty.label.copyWith(color: C.textTertiary, fontWeight: FontWeight.w500)),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: demo.failPaymentOnce,
              activeThumbColor: C.brandSecondary,
              title: Text('Fail the first payment (shows retry)', style: Ty.body.copyWith(color: C.textPrimary)),
              onChanged: (v) => demo.update((c) => c.failPaymentOnce = v),
            ),
          ])),
          CardBox(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('LIVE GPS PINCODE', style: Ty.overline.copyWith(color: C.textTertiary)),
            const SizedBox(height: SpiceSpace.s8),
            Wrap(spacing: SpiceSpace.s8, runSpacing: SpiceSpace.s8, children: [
              for (final p in const [('273001', 'Gorakhpur · served'), ('261001', 'Sitapur · served'), ('845401', 'Motihari · not served')])
                ChoiceChip(label: Text('${p.$1} · ${p.$2}'), selected: demo.gpsPincode == p.$1, onSelected: (_) => demo.update((c) => c.gpsPincode = p.$1)),
            ]),
          ])),
          const Padding(
            padding: EdgeInsets.fromLTRB(SpiceSpace.s16, SpiceSpace.s16, SpiceSpace.s16, 0),
            child: NoteBox(child: Text('Pincodes, distributors, rejection rates, names and amounts here are made up for the demo. Real values come from config and the backend.')),
          ),
        ]),
      ),
    );
  }
}
