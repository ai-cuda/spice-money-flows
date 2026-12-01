const M = require('./michael-components.js');
const { applyTheme } = require('/root/.claude/skills/synced/b42ca11b-3dfb-4dcf-ad25-7b6700cba9f9_720a5368-e5bd-4c7f-9dd6-a343e290b3e0/pptx/scripts/apply_theme.js');
const PNG = '/home/claude/m1/screens/png/';
const { pres, T } = M.newDeck('spice', { deckName: 'M1 journey optimisation', logoPath: 'spice-money-logo.png', logoAspect: 1.96 });
const W = M.W, MG = M.M;
pres.author = 'Alankrit Shrivastava';
pres.title = 'M1 journey optimisation: current vs proposed';

function txt(s, t, o) { s.addText(t, Object.assign({ isTextBox: true, margin: 0, fontFace: T.font }, o)); }
const AR = 412 / 892;
// phone screenshot with label above
function phone(s, id, x, y, h, label, tone) {
  const w = h * AR;
  s.addShape('roundRect', { x: x - 0.05, y: y - 0.05, w: w + 0.1, h: h + 0.1, rectRadius: 0.12, fill: { color: '1A1C4A' }, line: { type: 'none' } });
  s.addImage({ path: PNG + id + '.png', x, y, w, h, altText: label || id });
  if (label) txt(s, label, { x: x - 0.1, y: y + h + 0.1, w: w + 0.2, h: 0.36, fontSize: 9, color: tone || T.c.text, align: 'center', valign: 'top' });
  return w;
}
function groupLabel(s, text, x, y, w, kind) {
  const fill = kind === 'new' ? T.c.focus : 'C5CBD8';
  M.pill(s, T, { x, y, w, h: 0.28, text, fill, color: kind === 'new' ? 'FFFFFF' : T.c.text, size: 9 });
}
function arrow(s, x, y) { s.addShape('chevron', { x, y, w: 0.32, h: 0.42, fill: { color: T.c.focus }, line: { type: 'none' } }); }
function rail(s, x, y, w, h, head, items) {
  s.addShape('rect', { x, y, w, h, fill: { color: T.c.tint }, line: { type: 'none' } });
  txt(s, head.toUpperCase(), { x: x + 0.25, y: y + 0.2, w: w - 0.5, h: 0.25, fontSize: 9.5, bold: true, color: T.c.focus, charSpacing: 1.5 });
  const runs = [];
  items.forEach((it, i) => {
    runs.push({ text: it[0] + ' ', options: { bold: true, color: T.c.primary, bullet: { code: '25AA', indent: 12 } } });
    runs.push({ text: it[1], options: { color: T.c.text, breakLine: i < items.length - 1 } });
  });
  txt(s, runs, { x: x + 0.25, y: y + 0.55, w: w - 0.5, h: h - 0.75, fontSize: 11, valign: 'top', paraSpaceAfter: 8, margin: [0, 6, 0, 6] });
}

// ───────── 1. Cover
M.cover(pres, T, {
  kicker: 'M1 journey optimisation · for sign-off',
  title: 'Check serviceability and intent before CPV, not after',
  subtitle: 'Current vs proposed onboarding screens, with a demo app of the new flow',
  byline: 'Alankrit Shrivastava · Consumer payments · 1 Dec 2026',
});

// ───────── 2. Executive summary
let s = M.contentSlide(pres, T, { kicker: 'Executive summary', title: 'Three targeted gates cut **wasted CPV visits** without slowing good distributors' });
M.execSummary(s, T, { rows: [
  { label: 'WHY', sub: 'CPV is the costliest step', bullets: [
    [{ text: 'Full M1 before any check: ', b: true }, { text: 'mobile, OTP, shop, PAN, Aadhaar and bank all come before we test serviceability' }],
    [{ text: 'CPV rejections driven by ', b: true }, { text: 'missing physical shops and unwillingness to pay' }] ] },
  { label: 'WHAT', sub: 'four changes, one cohort rule', bullets: [
    [{ text: 'Pincode check at Shop Location: ', b: true }, { text: 'unserviceable leads stop before PAN, Aadhaar and bank' }],
    [{ text: '>50% CPV-rejection distributors only: ', b: true }, { text: 'shop photo + ₹99 non-refundable token (part of ₹499)' }],
    [{ text: 'Everyone: ', b: true }, { text: 'pick a preferred visit day and time on the CPV Pending screen' }] ] },
  { label: 'HOW', sub: 'what we need to decide', bullets: [
    [{ text: 'Approve the 3 asks ', b: true }, { text: 'in the approach note, with threshold and amount kept configurable' }],
    [{ text: 'Resolve 4 open questions: ', b: true }, { text: 'cohort before distributor mapping, slot capacity, refunds, the ₹400 balance' }] ] },
] });
M.source(s, T, { source: 'M1 Journey Optimization approach note (Swati Tyagi, 30 Nov 2026); Spice Money app v6.6.62 teardown (AOB7 module); team analysis' });

// ───────── 3. Today's journey
s = M.contentSlide(pres, T, { kicker: 'Today · as built in the app', title: 'Today a prospect clears **all four KYC steps** before we learn their pincode is not served' });
M.chevrons(s, T, { steps: [{ title: 'CAF consent' }, { title: 'Mobile & OTP' }, { title: 'Shop location' }, { title: 'PAN' }, { title: 'Aadhaar' }, { title: 'Bank ₹1' }, { title: 'Distributor' }, { title: 'Submitted' }], y: 1.62, h: 0.5, w: W - 2 * MG - 0.2, withText: false });
[['C01', 'Create account'], ['C03', '4 easy steps'], ['C04', 'Shop location'], ['C07', 'PAN'], ['C08', 'Aadhaar'], ['C09', 'Link bank'], ['C10', 'Pay ₹1'], ['C11', 'Application received']].forEach((p, i) => phone(s, p[0], MG + 0.1 + i * 1.53, 2.38, 2.95, p[1]));
M.takeaway(s, T, { label: 'SO WHAT', text: 'No serviceability, shop or intent signal reaches us until the CPV visit itself', y: 5.82 });
M.source(s, T, { note: 'Current screens rebuilt from the app\'s own layouts and copy (v6.6.62, AOB7); names and numbers are made up. In the app the distributor question appears right after Shop Location', y: 6.38 });

// ───────── 4. Proposed journey overview
s = M.contentSlide(pres, T, { kicker: 'Proposed · overview', title: 'Proposed flow adds **one check for everyone** and two hurdles only where CPV fails most' });
const steps = ['CAF consent', 'Mobile & OTP', 'Shop location', 'PAN', 'Aadhaar', 'Bank', 'Distributor', 'Submitted', 'CPV pending'];
const badges = { 2: ['1', '2'], 6: ['3'], 8: ['4'] };
const sw = (W - 2 * MG) / steps.length;
steps.forEach((t, i) => {
  const x = MG + i * sw, hot = badges[i];
  s.addShape(i === 0 ? 'homePlate' : 'chevron', { x, y: 1.75, w: sw + 0.1, h: 0.62, fill: { color: hot ? T.c.focus : T.c.primary }, line: { color: 'FFFFFF', width: 2 } });
  txt(s, t, { x: x + 0.22, y: 1.75, w: sw - 0.3, h: 0.62, fontSize: 9.5, bold: true, color: 'FFFFFF', align: 'center', valign: 'middle' });
  if (hot) hot.forEach((b, k) => { const bx = x + sw / 2 - hot.length * 0.17 + k * 0.34; s.addShape('ellipse', { x: bx, y: 2.47, w: 0.3, h: 0.3, fill: { color: 'FFFFFF' }, line: { color: T.c.focus, width: 1.5 } }); txt(s, b, { x: bx, y: 2.47, w: 0.3, h: 0.3, fontSize: 10, bold: true, color: T.c.focus, align: 'center', valign: 'middle' }); });
});
const boxes = [
  ['1', 'Everyone · Shop location', 'Pincode checked on confirm. Not serviceable: update pincode or exit, before PAN, Aadhaar and bank', T.c.focus],
  ['2', '>50% CPV rejection · Shop location', 'Capture a shop photo with live GPS. Everyone else: no change', 'B7791F'],
  ['3', '>50% CPV rejection · after Distributor', 'Pay ₹99 non-refundable token, part of the ₹499 CPV fee. Everyone else: skip', 'B7791F'],
  ['4', 'Everyone · CPV pending', 'Pick a preferred day and time window for the verification visit', T.c.focus],
];
const bw = (W - 2 * MG - 0.6) / 4;
boxes.forEach((bx, i) => {
  const x = MG + i * (bw + 0.2), y = 3.05;
  s.addShape('roundRect', { x, y, w: bw, h: 2.45, rectRadius: 0.06, fill: { color: 'FFFFFF' }, line: { color: bx[3], width: 1.5 } });
  s.addShape('ellipse', { x: x + 0.2, y: y + 0.22, w: 0.42, h: 0.42, fill: { color: bx[3] }, line: { type: 'none' } });
  txt(s, bx[0], { x: x + 0.2, y: y + 0.22, w: 0.42, h: 0.42, fontSize: 14, bold: true, color: 'FFFFFF', align: 'center', valign: 'middle' });
  txt(s, bx[1], { x: x + 0.75, y: y + 0.18, w: bw - 0.95, h: 0.52, fontSize: 11, bold: true, color: bx[3], valign: 'middle' });
  txt(s, bx[2], { x: x + 0.2, y: y + 0.85, w: bw - 0.4, h: 1.45, fontSize: 12, color: T.c.text, valign: 'top' });
});
M.takeaway(s, T, { label: 'COHORT RULE', text: 'Distributors at ≤50% CPV rejection (last 3 months) keep today\'s M1 unchanged, apart from the pincode check and slot picker', y: 5.85 });
M.source(s, T, { source: 'M1 Journey Optimization approach note, proposed process flow; team analysis', y: 6.4 });

// ───────── 5–8. Change slides
function change(kicker, title, cur, nw, railHead, railItems, src) {
  const s = M.contentSlide(pres, T, { kicker, title });
  const n = cur.length + nw.length, avail = W - 2 * MG - 3.4 - 0.6 - (n - 1) * 0.25, h = Math.min(3.95, avail / n / AR), y = 2.0, w = h * AR;
  let x = MG + 0.1;
  groupLabel(s, 'CURRENT', x, 1.6, cur.length * w + (cur.length - 1) * 0.25, 'cur');
  cur.forEach(p => { phone(s, p[0], x, y, h, p[1], T.c.muted); x += w + 0.25; });
  arrow(s, x - 0.05, y + h / 2 - 0.2); x += 0.5;
  groupLabel(s, 'PROPOSED', x, 1.6, nw.length * w + (nw.length - 1) * 0.25, 'new');
  nw.forEach(p => { phone(s, p[0], x, y, h, p[1]); x += w + 0.25; });
  const rx = Math.max(x + 0.1, 8.75);
  rail(s, rx, 1.6, W - MG - rx, 4.75, railHead, railItems);
  M.source(s, T, { note: src, y: 6.45, w: rx - MG - 0.2 });
  return s;
}
change('Change 1 · Everyone', 'Change 1 | Pincode serviceability is **checked at Shop Location**, before any KYC',
  [['C04', 'Confirm shop location'], ['C05', 'Enter address: PIN typed, never checked']],
  [['P01', 'Live GPS + instant check'], ['P02', 'Not served: update or exit'], ['P03', 'Update pincode']],
  'What changes', [
    ['Check on confirm:', 'pincode from live GPS checked against the serviceable list'],
    ['Clear exit:', 'unserviceable leads stop before PAN, Aadhaar and bank'],
    ['Locked address:', 'only shop number is editable, per CPO feedback'],
    ['Must be at shop:', 'no manual address path without live location'],
  ], 'Proposed screens use the Oct 2026 brand tokens (Helix). Pincodes, names and coordinates are made up');
change('Change 2 · >50% CPV rejection only', 'Change 2 | High-rejection distributors\' leads **photograph their shop** during the location step',
  [['C04', 'Today: location only']],
  [['P04', 'Guided camera'], ['P05', 'Review: GPS, time, match']],
  'What changes', [
    ['Who:', 'leads of distributors with >50% CPV rejection in the last 3 months'],
    ['Proof of shop:', 'photo with live GPS and timestamp, checked against the shop pin'],
    ['Guidance, not rules:', 'signboard visible, shop open, daylight'],
    ['Open:', 'cohort must be known at this step, but the distributor is mapped after it (slide 10)'],
  ], 'Shop photo: "Grocery Store – Budhibili – Dhenkanal" by Biswarup Ganguly, CC BY 3.0, via Wikimedia Commons; tone-corrected');
change('Change 3 · >50% CPV rejection only', 'Change 3 | A **₹99 non-refundable token** filters low-intent leads before M1 completes',
  [['C10', 'Today: only ₹1 penny drop'], ['C11', 'Straight to status']],
  [['P06', 'Pay ₹99 of ₹499'], ['P07', 'Submitted, ₹99 received']],
  'What changes', [
    ['Who:', 'same >50% cohort; everyone else submits as today'],
    ['Amount:', '₹99 now, ₹400 later in M2/CPV, ₹499 total; amount kept configurable'],
    ['Said upfront:', 'non-refundable shown before payment, next to the breakdown'],
    ['Pay with:', 'any UPI app, or a QR from another phone'],
  ], 'Amounts per the approach note. UPI ref and application numbers are made up');
change('Change 4 · Everyone', 'Change 4 | Prospects **pick a visit day and time** so CPV reaches them on the first attempt',
  [['C11', 'Today: wait for a call']],
  [['P08', 'Pick day and window'], ['P09', 'Visit booked']],
  'What changes', [
    ['Where:', 'CPV Pending screen, right after M1 submit'],
    ['Choice:', 'next 5 days × morning, afternoon or evening'],
    ['Reassurance:', 'booked visit on the timeline, change time any time'],
    ['Open:', 'slot capacity and who owns rescheduling (slide 10)'],
  ], 'Day and time windows illustrative; slot rules not yet defined by Ops');

// ───────── 9. Cohort matrix
s = M.contentSlide(pres, T, { kicker: 'Who sees what', title: 'Good distributors\' leads see **only two small additions**; PAN, Aadhaar and bank are untouched' });
const hdr = ['Step', 'Today', '≤50% CPV rejection', '>50% CPV rejection'].map((t, i) => ({ text: t, options: { bold: true, color: 'FFFFFF', fill: { color: i === 3 ? T.c.focus : T.c.primary }, align: i ? 'center' : 'left' } }));
const NEW = { text: 'New', options: { bold: true, color: T.c.focus, align: 'center' } };
const same = () => ({ text: 'Same as today', options: { color: T.c.muted, align: 'center' } });
const rowsT = [
  ['CAF consent, mobile & OTP', 'Yes', same(), same()],
  ['Shop location', 'GPS pin or typed address', { text: '+ pincode check', options: { bold: true, color: T.c.primary, align: 'center' } }, { text: '+ pincode check + shop photo', options: { bold: true, color: T.c.focus, align: 'center' } }],
  ['PAN · Aadhaar · Bank (₹1 refundable)', 'Yes', same(), same()],
  ['Distributor mapping', 'Yes', same(), same()],
  ['Payment before submit', 'None', same(), { text: '₹99 non-refundable token', options: { bold: true, color: T.c.focus, align: 'center' } }],
  ['CPV Pending screen', 'Status + call buttons', { text: '+ pick visit slot', options: { bold: true, color: T.c.primary, align: 'center' } }, { text: '+ pick visit slot', options: { bold: true, color: T.c.primary, align: 'center' } }],
].map((r, i) => r.map((c, j) => { const o = typeof c === 'string' ? { text: c, options: {} } : c; o.options = Object.assign({ fill: { color: i % 2 ? 'FFFFFF' : T.c.tint }, color: j === 0 ? T.c.primary : T.c.text, bold: j === 0, align: j ? 'center' : 'left' }, o.options); return o; }));
s.addTable([hdr, ...rowsT], { x: MG, y: 1.7, w: W - 2 * MG, colW: [3.4, 2.6, 2.6, 3.633], rowH: 0.56, fontFace: T.font, fontSize: 11, valign: 'middle', border: { type: 'solid', color: 'FFFFFF', pt: 1 }, margin: [0.04, 0.12, 0.04, 0.12] });
M.takeaway(s, T, { label: 'SO WHAT', text: 'Friction lands only where CPV fails most; the threshold should live in a config table, not code', y: 5.85 });
M.source(s, T, { source: 'M1 Journey Optimization approach note; reviewer comments (1 Dec 2026)', y: 6.4 });

// ───────── 10. Open questions
s = M.contentSlide(pres, T, { kicker: 'Before sign-off', title: 'Four open questions decide whether the cohort rules **work in the real app**' });
M.cards(s, T, { cols: 4, y: 1.7, h: 4.05, cards: [
  { tag: 'Q1 · ORDER', title: 'Cohort is known too late', body: 'The app asks for the distributor after Shop Location, so the shop-photo step can\'t tell which cohort applies. Option A (in the demo app): ask for the distributor first. Option B: take the photo right after mapping. Also decide the cohort for leads with no distributor.' },
  { tag: 'Q2 · CONFIG', title: 'Threshold & amount as config', body: '>50% rejection and ₹99 should be configurable. Needs a CPV-rate table by region × distributor, refreshed in real time or in batches.' },
  { tag: 'Q3 · OPS', title: 'Can Ops honour a slot?', body: 'What are the slots and how many visits fit in each? Slot management is a system in itself. Confirm Ops and business can staff it before we build it.' },
  { tag: 'Q4 · MONEY', title: 'Refunds and the ₹400 balance', body: 'If CPV rejects for our reasons (pincode later found unserved, no visit), is ₹99 still kept? How and when is ₹400 collected in M2? Compliance sign-off on "non-refundable" copy.' },
] });
M.takeaway(s, T, { label: 'ASK', text: 'Owners for Q1–Q4 this week; build can start on the pincode check in parallel', y: 5.95 });

// ───────── 11. Closing / approvals
M.closing(pres, T, { kicker: 'Approvals requested', title: 'Sign off three changes, then try the demo app; we build the pincode check first', steps: [
  'Immediate pincode serviceability check at the Shop Location step, for all leads',
  'Shop photo + ₹99 non-refundable token (toward ₹499) only for distributors with >50% CPV rejection in the last 3 months',
  'Preferred day and time slot on the CPV Pending screen, subject to Ops confirming slot capacity',
  'Demo APK of the proposed flow is ready to try; cohort can be switched inside the app',
], sign: 'Thank you.' });

// ───────── Appendix: all screens
function gallery(kicker, title, ids) {
  const s = M.contentSlide(pres, T, { kicker, title });
  const h = 3.9, w = h * AR, gap = (W - 2 * MG - ids.length * w) / (ids.length - 1);
  ids.forEach((p, i) => phone(s, p[0], MG + i * (w + gap), 1.75, h, p[1]));
  M.source(s, T, { note: 'Names, numbers, pincodes and coordinates are made up', y: 6.38 });
}
gallery('Appendix · Current screens', 'Appendix A | Current M1 screens, rebuilt from the app (1 of 2)', [['C01', 'Create account'], ['C02', 'OTP'], ['C03', '4 easy steps'], ['C04', 'Shop location'], ['C05', 'Enter address'], ['C06', 'Distributor']]);
gallery('Appendix · Current screens', 'Appendix A | Current M1 screens, rebuilt from the app (2 of 2)', [['C07', 'PAN'], ['C08', 'Aadhaar'], ['C09', 'Link bank'], ['C10', 'Pay ₹1'], ['C11', 'Application received']]);
gallery('Appendix · Proposed screens', 'Appendix B | Proposed screens (1 of 2)', [['P01', 'Shop + pincode'], ['P02', 'Not served'], ['P03', 'Update pincode'], ['P04', 'Shop photo'], ['P05', 'Photo review']]);
gallery('Appendix · Proposed screens', 'Appendix B | Proposed screens (2 of 2)', [['P06', '₹99 token'], ['P07', 'Submitted'], ['P08', 'Pick slot'], ['P09', 'Visit booked']]);

(async () => {
  await pres.writeFile({ fileName: 'M1_Journey_Optimisation_Current_vs_Proposed.pptx' });
  console.log('written');
})();
