import json
W = '/home/claude/work/'
css = open(W + 'base.css').read()
ICONS = json.load(open(W + 'icons.json'))
A = json.load(open(W + 'pack/assets.json'))
QR = open(W + 'qr.svg').read()

def I(k): return f'<img src="{ICONS[k]}" alt="">' if k in ICONS else ''
def img(k, s=''): return f'<img src="{A[k]}" alt="" style="{s}">'

SB = '<div class="sb"><span>11:52</span><span>5G ▮▮▮ 80%</span></div>'
def TB(title='', extra=''):
    return f'<div class="tb"><button class="ib"><span class="chev"></span></button><span style="flex:1;min-width:0">{title}</span>{extra}</div>'
def BLUEBAR(title, extra=''):
    return f'<div class="bbar"><span class="barr">←</span><span style="flex:1">{title}</span>{extra}</div>'
def tile(k, n, tag='', icon_html=None):
    t = f'<span class="tag">{tag}</span>' if tag else '<span class="tag" style="visibility:hidden">.</span>'
    ic = icon_html if icon_html is not None else I(k)
    return f'<div class="tile">{t}<i>{ic}</i>{n}</div>'

BANK = [['cw', 'Cash Withdraw'], ['ms', 'Mini Statement'], ['cd', 'Cash Deposit'], ['be', 'Balance Enquiry'], ['ucp', 'UPI Cash Point', 'NEW'], ['atm', 'Spice ATM'], ['dmt', 'Money Transfer'], ['axis', 'AXIS Banking'], ['nsdl', 'NSDL Banking'], ['loans', 'Loans'], ['suraksha', 'Suraksha Plans', 'NEW'], ['cc', 'Credit Cards', 'NEW']]
BILLS = [['mob', 'Mobile Prepaid'], ['loan', 'Loan Repayment', 'Get Com..'], ['elec', 'Electricity'], ['dth', 'DTH'], ['agent', 'Agent Collection'], ['cc', 'Credit Card'], ['fastag', 'FASTag', 'Get Com..'], ['nhai', 'NHAI E-Notice', 'NEW']]
MORE = [['edu', 'Education Fees'], ['water', 'Water'], ['gas', 'Gas Pipeline'], ['housing', 'Housing Society'], ['ins', 'Life Insurance'], ['mtax', 'Municipal Taxes'], ['bb', 'Broadband Postpaid'], ['landline', 'Landline Postpaid'], ['lic', 'LIC']]

def sec(title, tiles, right=''):
    return f'<div class="sec"><div class="h">{title}{right}</div><div class="grid4">{"".join(tiles)}</div></div>'


def SV(p):
    return f'<svg viewBox="0 0 24 24" width="26" height="26" fill="none" stroke="url(#gg)" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><defs><linearGradient id="gg" x1="0" x2="1"><stop offset="0" stop-color="#293897"/><stop offset="1" stop-color="#ec1c23"/></linearGradient></defs>{p}</svg>'
ICQR = SV('<rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><path d="M14 14h3v3h-3zM20 14v.01M14 20h.01M17 20h4v-3"/>')
ICDL = SV('<path d="M12 3v12M7 10l5 5 5-5"/><path d="M4 17v2a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-2"/>')
ICSPK = SV('<rect x="6" y="2.5" width="12" height="19" rx="3"/><circle cx="12" cy="14" r="3.5"/><circle cx="12" cy="6.5" r="1"/>')
ICBANK = SV('<path d="M3 9l9-5 9 5M5 9v9M9.5 9v9M14.5 9v9M19 9v9M3 21h18"/>')
ICGRP = SV('<circle cx="9" cy="8" r="3"/><circle cx="17" cy="9" r="2.3"/><path d="M3 20c0-3.3 2.7-6 6-6s6 2.7 6 6M15 14.5c2.6.1 5 1.9 5 5"/>')
ICGRP2 = SV('<circle cx="9" cy="8" r="3"/><circle cx="17" cy="9" r="2.3"/><path d="M3 20c0-3.3 2.7-6 6-6s6 2.7 6 6M15 14.5c2.6.1 5 1.9 5 5"/><path d="M19 2v4M17 4h4"/>')
ICKYC = SV('<rect x="3" y="5" width="18" height="14" rx="2"/><circle cx="9" cy="11" r="2.2"/><path d="M5.5 16.5c.6-1.6 2-2.5 3.5-2.5s2.9.9 3.5 2.5M14 10h4M14 13h3"/>')

ic_sm = lambda k, s='width:26px;height:26px;object-fit:contain': img(k, s)
GLYPH = lambda g, c='#293897': f'<span style="font-size:20px;color:{c}">{g}</span>'

HBAR = '''<div class="hbar"><div><b>₹18,450</b><small>Wallet Balance</small></div><span class="hic">👁</span><span class="hic">⟳</span><span class="vip">VIP</span><span class="hic">🔔</span></div>'''
PROMO = '<div class="promo"><span class="pk">Har Krishi<br>Product Par</span><span class="pc"><b>5%</b> Tak Commission</span><span class="pv">Visit Dehaat Store</span><div class="dots"><i></i><i></i><i></i><i></i></div></div>'
NAV = '<div class="navb hnav"><button>⌂<br>Services</button><button>☰<br>History</button><button>?<br>Help</button><button>◉<br>Account</button></div>'

SP_TILES = [tile('', 'Add Cash', '', ic_sm('addcash')), tile('', 'Withdraw Cash', '', ic_sm('cwcash')), tile('', 'Spice Pay Card', 'NEW', ic_sm('spcard', 'width:30px;height:22px;object-fit:contain')), tile('', 'Full KYC Wallet', '', ICKYC)]
AP_TILES = [tile('', 'Accept Payment', '', ICQR), tile('', 'Download QR', '', ICDL), tile('', 'Speaker QR', 'NEW', ICSPK), tile('', 'Settlement Account', '', ICBANK)]
GOV_TILES = [tile('', 'Apply PAN Card', '', ic_sm('pan')), tile('', 'Apply ePAN Card', '', ic_sm('epan'))]
SHG_TILES = [tile('', 'SHG-Bank Withdraw', '', ICGRP), tile('', 'SHG-Bank Deposit', '', ICGRP2)]

def home(part):
    body = ''
    if part == 1:
        body = HBAR + PROMO + sec('Banking Services <span class="aeps">AePS</span>', [tile(*t) for t in BANK]) + '<div class="strip">▶ <span>Session Dekhein aur Certificate Paen</span> ›</div>' + sec('Recharges and Bills', [tile(*t) for t in BILLS], '<span class="lnk">View More ▾</span>')
    elif part == 2:
        body = sec('Recharges and Bills', [tile(*t) for t in BILLS + MORE], '<span class="lnk">View Less ▴</span>') + sec('Spice Pay', SP_TILES)
    else:
        body = sec('Spice Pay', SP_TILES) + sec('Accept Payments', AP_TILES) + sec('Government Services', GOV_TILES) + sec('SHG Services', SHG_TILES)
    return SB + f'<div class="view homev">{body}<div style="height:60px"></div><div class="pill">🪙 Pay Bills: Earn Instantly ›</div></div>' + NAV

S = []  # (id, module, title, html)
def add(i, m, t, h): S.append((i, m, t, h))

# ---------------- LOGIN ----------------
add('L01', 'Login UI', 'Splash', f'''<div class="splash">{img('logo','width:220px')}</div>''')
add('L02', 'Login UI', 'Welcome', SB + '''<div class="view"><div class="wel"><div class="welart"><div class="welcircle">₹</div></div>
  <h3>Apne gaon mein banking ka<br>bharosemand kendra banein</h3><p class="muted">AePS, money transfer, bill payments and more — all from one app.</p>
  <div class="wdots"><i class="on"></i><i></i><i></i></div></div>
  <div class="twob" style="display:flex;gap:10px;padding:0 16px 18px"><button class="abtn">Login</button><button class="abtn">Create account</button></div></div>''')
perm = [('📱', 'Device Information', 'To allow read-only access to phone state, number and network information for verification and security.'), ('📍', 'Location & Security', 'We use your location to make sure it’s you, not someone else.'), ('📷', 'Camera & Media', 'To capture document photos and take live selfies.'), ('🔔', 'Notifications & Offers', 'To keep you updated on transaction alerts and offers.'), ('👤', 'Accounts / Contacts', 'To create an account using Google accounts saved on your device.')]
add('L03', 'Login UI', 'Allow permissions', SB + '<div class="view"><div class="pad"><div style="text-align:center;font-size:34px">🛡️</div><h3 class="t" style="text-align:center">Allow permissions for best experience.</h3>' + ''.join(f'<div class="pcard"><span>{a}</span><div><b>{b}</b><small>{c}</small></div></div>' for a, b, c in perm) + '</div></div><div class="foot"><button class="abtn" style="width:100%">Proceed</button></div>')
LOGHDR = f'<div class="tb">{img("logo","height:30px")}<span style="flex:1"></span><span class="ib" style="border-radius:50%">?</span></div>'
add('L04', 'Login UI', 'Login – Adhikari ID & password', SB + LOGHDR + '''<div class="view"><div class="pad"><h3 class="t">Login</h3>
  <div class="fld"><label>Adhikari ID</label><input value="SDL61842"></div><span class="lnk" style="text-align:right">Forgot Adhikari ID?</span>
  <div class="fld"><label>Password</label><input value="••••••••••" type="text"></div><span class="lnk" style="text-align:right">Forgot Password?</span>
  <label class="chk"><span class="cb">✓</span> I agree to the Terms &amp; Conditions and Privacy Policy</label>
  <button class="abtn">Proceed</button><div class="or"><span>OR</span></div><button class="abtn o">☝ Login with Fingerprint</button>
  <div style="flex:1"></div><p class="muted" style="margin:0">Don't have an Spice Money ID?</p><span class="lnk">Create new account →</span></div></div>''')
add('L05', 'Login UI', 'Login – PIN', SB + LOGHDR + '''<div class="view"><div class="pad"><h3 class="t">Login</h3><p class="muted" style="margin:0">Welcome back, <b style="color:#181b25">Ramesh Kumar Yadav</b><br>Adhikari ID: SDL61842</p>
  <p style="margin:8px 0 0;font-weight:700">Enter PIN</p><div class="pins"><i>•</i><i>•</i><i>•</i><i></i></div><span class="lnk" style="text-align:right">Forgot PIN?</span>
  <button class="abtn" disabled>Proceed</button><div class="or"><span>OR</span></div><button class="abtn o">☝ Login with Fingerprint</button></div>
  <div class="kpad">''' + ''.join(f'<b>{k}</b>' for k in '123456789') + '<b></b><b>0</b><b>⌫</b></div></div>')
add('L06', 'Login UI', 'Forgot PIN', SB + f'<div class="tb"><button class="ib"><span class="chev"></span></button>{img("logo","height:26px")}</div>' + '''<div class="view"><div class="pad"><h3 class="t">Forget PIN</h3><p class="muted" style="margin:-6px 0 4px">Confirm your Adhikari ID</p>
  <div class="fld"><label>Adhikari ID</label><input value="SDL61842"></div><button class="abtn">Verify and send OTP</button></div></div>''')

# ---------------- DASHBOARD ----------------
add('D01', 'Main Dashboard', 'Home – top (wallet, banner, Banking Services)', home(1))
add('D02', 'Main Dashboard', 'Home – Recharges and Bills (View More open)', home(2))
add('D03', 'Main Dashboard', 'Home – Spice Pay, Accept Payments, Government & SHG Services', home(3))
hist = [('Cash Withdraw', 'AePS · SBI ••4471', '₹3,000', 'Success', '02/12/2026 11:31'), ('Electricity', 'UPPCL · 2216471093', '₹1,286', 'Success', '02/12/2026 10:58'), ('Money Transfer', 'To Sunita Devi', '₹5,000', 'Success', '01/12/2026 18:20'), ('Add Cash', 'Spice Pay · 98390 41276', '₹2,000', 'Success', '01/12/2026 16:02'), ('Mobile Prepaid', 'Jio · 79055 18342', '₹349', 'Pending', '01/12/2026 12:44'), ('Balance Enquiry', 'AePS · BoB ••0932', '₹0', 'Success', '30/11/2026 17:10')]
add('D04', 'Main Dashboard', 'History tab', SB + '<div class="tb">Transaction History<span style="flex:1"></span><span class="sbtn">Filter ⏷</span></div><div class="view"><div class="chips"><span class="on">All</span><span>AePS</span><span>BBPS</span><span>DMT</span><span>Spice Pay</span></div>' + ''.join(f'<div class="hrow"><div><b>{a}</b><small>{b}</small><small>{e}</small></div><div style="text-align:right"><b>{c}</b><small class="{"okc" if d=="Success" else "pdc"}">{d}</small></div></div>' for a, b, c, d, e in hist) + '</div>' + NAV.replace('<button>⌂', '<button style="color:#5b6178">⌂').replace('<button>☰', '<button style="color:#293897">☰'))

# ---------------- SPICE PAY ----------------
add('S01', 'Spice Pay', 'Add cash – customer details', SB + BLUEBAR('Add cash') + '''<div class="view"><div class="pad"><div class="row2"><b style="font-size:16px">Customer Details</b><span class="htu">▶ How to use?</span></div>
  <div class="fld"><label>Please enter mobile number</label><input value="98390 41276"></div>
  <div class="cust"><span>👤</span><div><small class="muted">Customer Name</small><b>Pooja Verma</b></div><span class="okc">✓ Verified</span></div>
  <div class="fld amt"><label>Enter Amount</label><input value="₹ 2,000"></div>
  <div class="qa"><span>100</span><span>200</span><span>500</span><span class="on">1000</span></div></div></div><div class="foot"><button class="abtn" style="width:100%">Deposit Cash</button></div>''')
add('S02', 'Spice Pay', 'Add cash – charges confirmation', SB + BLUEBAR('Add cash') + '''<div class="view" style="filter:blur(.3px)"><div class="pad"><b>Customer Details</b><div class="fld"><label>Mobile number</label><input value="98390 41276"></div></div></div>
  <div class="scrim"><div class="sheet"><h4>Cash Deposit Charges for ₹2,000</h4><div class="rows"><div><span>Customer</span><span>Pooja Verma</span></div><div><span>Mobile Number</span><span>98390 41276</span></div><div><span>Adhikari ID</span><span>SDL61842</span></div><div><span>Deposit amount</span><span>₹2,000.00</span></div><div><span>Charges</span><span>₹10.00</span></div><div class="sum"><span>Total amount to be paid</span><span>₹2,010.00</span></div></div><button class="abtn">Confirm</button></div></div>''')
add('S03', 'Spice Pay', 'Add cash – success receipt', SB + '''<div class="view"><div class="rh ok" style="text-align:center;justify-items:center"><span style="font-size:40px">✔</span><b>Cash Deposited Successfully</b><span class="amt">₹2,000</span><small>02/12/2026 · 11:52 AM</small></div>
  <div class="pad"><b>Details</b><div class="row2" style="justify-content:flex-start;gap:10px">''' + img('sppay', 'height:28px') + '''<div><b>Spice Pay</b><small class="muted" style="display:block">Customer's Account</small></div></div>
  <dl class="kv"><dt>Mobile Number</dt><dd>98390 41276</dd><dt>Service Request No</dt><dd>SPQ2612021152488</dd><dt>Name</dt><dd>Pooja Verma</dd><dt>Transaction ID</dt><dd>SP61842T7730914</dd><dt>RRN Number</dt><dd>633611728405</dd></dl>
  <span class="lnk">⤴ Share customer receipt</span><span class="lnk">⤓ Download Customer Receipt</span><span class="muted" style="font-size:12px">Need help with this transcation? ›</span></div></div><div class="foot"><button class="abtn" style="width:100%;background:#293897">Home</button></div>''')
add('S04', 'Spice Pay', 'Withdraw cash – customer details', SB + BLUEBAR('Withdraw cash') + '''<div class="view"><div class="pad"><div class="row2"><b style="font-size:16px">Customer Details</b><span class="htu">▶ How to use?</span></div>
  <div class="fld"><label>Please enter mobile number</label><input value="70078 26519"></div>
  <div class="cust"><span>👤</span><div><small class="muted">Customer Name</small><b>Mohd Salim Ansari</b></div><span class="okc">✓ Verified</span></div>
  <div class="notebox">Ask the customer to open <b>Spice Pay</b> on their phone, enter the amount and show the withdrawal QR.</div></div></div><div class="foot"><button class="abtn" style="width:100%">▦ Scan QR</button></div>''')
add('S05', 'Spice Pay', 'Withdraw cash – scan customer QR', '<div class="sb" style="background:#000;color:#ccc"><span>11:53</span><span>5G ▮▮▮ 80%</span></div><div class="view cam"><div class="bbar" style="background:transparent"><span class="barr">←</span><span>Spice Money QR Code</span></div><div class="scanbox2">' + QR + '<i class="c1"></i><i class="c2"></i><i class="c3"></i><i class="c4"></i><div class="laser"></div></div><p style="color:#fff;text-align:center;padding:0 30px">Scan the QR code which is available in the customers phone</p></div>')
add('S06', 'Spice Pay', 'Withdraw cash – success', SB + '''<div class="view"><div class="rh ok" style="text-align:center;justify-items:center"><span style="font-size:40px">✔</span><b>Cash Withdrawn Successfully</b><span class="amt">₹1,500</span><small>02/12/2026 · 11:55 AM</small><small style="background:rgba(255,255,255,.2);padding:4px 10px;border-radius:8px">Hand over ₹1,500 cash to the customer</small></div>
  <div class="pad"><b>Details</b><dl class="kv"><dt>Mobile Number</dt><dd>70078 26519</dd><dt>Service Request No</dt><dd>SPQ2612021155102</dd><dt>Name</dt><dd>Mohd Salim Ansari</dd><dt>Transaction ID</dt><dd>SP61842T7731102</dd><dt>RRN Number</dt><dd>633611730977</dd></dl><span class="lnk">⤴ Share customer receipt</span><span class="lnk">⤓ Download Customer Receipt</span></div></div><div class="foot"><button class="abtn" style="width:100%;background:#293897">Home</button></div>''')
crm = [('Pooja Verma', '98390 41276', '₹2,000', '₹8.20'), ('Mohd Salim Ansari', '70078 26519', '₹1,500', '₹6.15'), ('Kamla Devi', '94152 77031', '₹800', '₹3.28'), ('Rajesh Pal', '63860 14492', '₹3,200', '₹13.12')]
add('S07', 'Spice Pay', 'Spice Pay CRM dashboard', SB + TB('Spice Pay Customers') + '''<div class="view"><div class="pad"><div class="kpis"><div><small>Total Customers</small><b>46</b></div><div><small>Active this month</small><b>29</b></div><div><small>Earnings (Dec)</small><b>₹412</b></div></div>
  <div class="growcard"><b>Grow more</b><small>Refer Spice Pay to 10 more customers this month and earn extra ₹2 per transaction.</small><span class="sbtn">Refer now</span></div>
  <b>Recent customers</b>''' + ''.join(f'<div class="hrow" style="margin:0"><div><b>{a}</b><small>{b}</small></div><div style="text-align:right"><b>{c}</b><small class="okc">Earned {d}</small></div></div>' for a, b, c, d in crm) + '</div></div>')

# ---------------- ACCEPT PAYMENTS ----------------
add('A01', 'Accept Payments', 'Activate Bluetooth speaker QR', SB + TB('Accept Payments') + '''<div class="view"><div class="pad" style="text-align:center"><div class="spk">🔊<span>₹</span></div><h3 class="t">Spice Money Bluetooth Speaker QR</h3><p class="muted">Click on proceed to activate your Spice Money Bluetooth Speaker QR</p>
  <div class="steps"><div><i>1</i>Switch on the speaker and keep Bluetooth on</div><div><i>2</i>Pair it with this phone</div><div><i>3</i>Hear every payment announced in Hindi</div></div></div></div>
  <div class="foot" style="flex-direction:column;gap:6px"><button class="abtn" style="width:100%">Proceed</button><small class="muted">Don't have a Bluetooth speaker? <span class="lnk">Contact your distributor</span></small></div>''')
add('A02', 'Accept Payments', 'Accept payment – business & QR', SB + TB('Accept Payment') + '''<div class="view"><div class="pad"><div class="biz"><div><small>Business Today</small><b>₹4,820</b></div><div><small>Business this Month</small><b>₹61,340</b></div></div>
  <div class="limit"><span>Monthly limit used</span><div class="bar"><i style="width:41%"></i></div><span class="sbtn">Increase</span></div>
  <div class="qrcard"><small>Scan QR to pay</small><b>Yadav Mobile &amp; Kirana</b><div class="qrb">''' + QR + '''</div><small class="muted">UPI ID: spice.sdl61842@spicemoney</small><div class="row2" style="justify-content:center;gap:24px"><span class="lnk">⤓ Download</span><span class="lnk">⤴ Share</span></div></div>
  <div class="or"><span>or</span></div><b>Generate a QR code</b><div class="row2" style="gap:8px"><div class="fld" style="flex:1"><label>Enter amount</label><input value=""></div><button class="abtn" style="width:auto;background:#293897">Generate QR</button></div>
  <small class="muted">🛡 More secure and assured payment confirmation with receipt</small>
  <div class="row2"><b>Settlement Bank Account</b><span class="lnk">CHANGE</span></div><div class="cust"><span>🏦</span><div><b>State Bank of India</b><small class="muted">A/c ••••4471 · SBIN0002193</small></div></div></div></div>''')
add('A03', 'Accept Payments', 'Generated amount QR', SB + TB('Accept Payment') + '''<div class="view"><div class="pad" style="align-items:center;text-align:center"><small class="muted">To pay</small><b style="font-size:30px">₹650</b><b>Yadav Mobile &amp; Kirana</b><div class="qrb" style="width:210px">''' + QR + '''</div><div class="timer">⏱ QR valid for 04:52</div><small class="muted">Ask the customer to scan with any UPI app</small>
  <div class="row2" style="gap:24px"><span class="lnk">⤓ Download QR Code</span><span class="lnk">⤴ Share QR Code</span></div></div></div>''')
add('A04', 'Accept Payments', 'Payment received', SB + '''<div class="view"><div class="rh ok" style="text-align:center;justify-items:center"><span style="font-size:40px">✔</span><b>Payment Received</b><span class="amt">₹650</span><small>02/12/2026 · 12:04 PM</small></div><div class="pad"><dl class="kv"><dt>From</dt><dd>Anil Kushwaha</dd><dt>UPI Ref No.</dt><dd>633611744210</dd><dt>Paid to</dt><dd>Yadav Mobile &amp; Kirana</dd><dt>Settlement</dt><dd>SBI ••4471</dd></dl><div class="notebox">🔊 “Spice Money par 650 rupaye prapt hue” — announced on your speaker</div></div></div><div class="foot"><button class="abtn" style="width:100%;background:#293897">Home</button></div>''')
add('A05', 'Accept Payments', 'Download / share QR', SB + TB('My QR Code') + '''<div class="view"><div class="pad" style="align-items:center;text-align:center"><div class="stand"><div class="sth">''' + img('logo', 'height:22px;background:#fff;border-radius:6px;padding:2px 6px') + '''</div><b>Yadav Mobile &amp; Kirana</b><div class="qrb" style="width:180px">''' + QR + '''</div><small>Scan &amp; pay with any UPI app</small></div>
  <div class="twob" style="display:flex;gap:10px;width:100%"><button class="abtn o">⤓ Download QR Code</button><button class="abtn">⤴ Share QR Code</button></div>
  <div class="notebox" style="text-align:left"><b>Dos and Don't</b><br>✓ Paste the QR where customers can see it<br>✓ Check the amount on the speaker or app before handing over goods<br>✗ Don't accept screenshots as proof of payment</div><span class="lnk">HOW TO USE?</span></div></div>''')

# ---------------- GOVERNMENT ----------------
docs = ['Birth Certificate', 'Passport', 'Driving License', 'Voter ID Card', '10th/Matriculation Certificate', 'Pension Order', 'Domicile or Marriage Certificate', 'Government ID Card', 'Affidavit showing DOB']
govsheet = lambda t: home(3).replace('<div class="navb', '<div class="scrim"><div class="sheet"><h4>⚠ Important PAN Update</h4><p style="margin:0">As per recent Income Tax Act guidelines, Aadhaar cannot be used as proof for Date of Birth (DOB) for PAN applications.</p><b style="font-size:12.5px">Below are the valid documents for proof of Date of Birth (DOB)</b><ul class="docs">' + ''.join(f'<li>{d}</li>' for d in docs) + f'</ul><label class="chk"><span class="cb" style="background:#fff;color:#fff;border:1.5px solid #9aa0b5">✓</span> Don\'t show again</label><button class="abtn">Proceed</button></div></div><div class="navb', 1)
add('G02', 'Government Services', 'Apply PAN Card – Important PAN Update', govsheet('PAN'))
add('G03', 'Government Services', 'Service not available (PAN switched off)', home(3).replace('<div class="navb', '<div class="scrim c"><div class="dlg"><b style="font-size:16px">Service not available</b><p class="muted">Apply PAN Card service is temporarily unavailable in your login. Please try again later or contact your distributor.</p><div class="row"><span class="lnk">OK</span></div></div></div><div class="navb', 1))

# ---------------- SHG ----------------
SHGHDR = SB + TB('SHG Services', '<span class="sbtn">KNOW MORE</span>')
def shgform(filled):
    bank = '<div class="cust"><span>🏦</span><div><small class="muted">Customer\'s bank</small><b>Bank of Baroda</b></div><span class="lnk">Change</span></div>' if filled else '<b style="font-size:13px">Select bank</b><div class="banks"><span>SBI</span><span>BoB</span><span>PNB</span><span>UCO</span><span>BOI</span><span>CBI</span></div><span class="lnk" style="text-align:right">View all banks ›</span>'
    v = (lambda x: x) if filled else (lambda x: '')
    return SHGHDR + f'''<div class="view"><div class="pad"><b style="font-size:13px">Transaction type</b><div class="seg2"><span class="on">SHG-Bank Withdraw</span><span>SHG-Bank Deposit</span></div>{bank}
  <div class="fld"><label>Enter Bank Account Number</label><input value="{v('2908 0100 1173 46')}"></div><div class="fld"><label>Enter Mobile Number</label><input value="{v('94530 16827')}"></div>
  <div class="fld amt"><label>Enter Amount</label><input value="{v('₹ 5,000')}"></div><div class="qa"><span>500</span><span>1000</span><span>2000</span><span {'class="on"' if filled else ''}>5000</span></div>
  <div class="voice"><span>🔊</span><div style="flex:1"><b>Play voice alert for this transaction</b><small class="muted">Is transaction ke liye voice alert bajaye</small></div><span class="yn"><i class="on">Yes</i><i>No</i></span></div></div></div>
  <div class="foot"><button class="abtn" style="width:100%" {'' if filled else 'disabled'}>Fetch Customer's details</button></div>'''
add('H01', 'SHG Services', 'SHG-Bank Withdraw – form', shgform(False))
add('H02', 'SHG Services', 'SHG-Bank Withdraw – filled', shgform(True))
add('H03', 'SHG Services', 'Account details & beneficiaries', SHGHDR + '''<div class="view"><div class="pad"><b>Account details</b><dl class="kv"><dt>Bank Name</dt><dd>Bank of Baroda</dd><dt>Mobile Number</dt><dd>94530 16827</dd><dt>Account Number</dt><dd>2908 0100 1173 46</dd><dt>Withdrawal Amount</dt><dd>₹5,000</dd></dl>
  <b>Your account beneficiaries</b><div class="bens"><label><span class="rb on"></span><div><b>Lakshmi Mahila Swayam Sahayata Samooh</b><small class="muted">Treasurer · Geeta Devi</small></div></label><label><span class="rb"></span><div><b>Lakshmi Mahila Swayam Sahayata Samooh</b><small class="muted">President · Savitri Kushwaha</small></div></label></div>
  <div class="row2"><b>Choose Device</b><span class="lnk">Change/Add device</span></div><div class="cust"><span>☝</span><div><b>Mantra MFS110 L1</b><small class="okc">Connected · RD service ready</small></div></div></div></div><div class="foot"><button class="abtn" style="width:100%">Scan finger</button></div>''')
add('H04', 'SHG Services', 'Fingerprint capture', SHGHDR + '<div class="view" style="filter:blur(.4px)"><div class="pad"><b>Account details</b><dl class="kv"><dt>Bank Name</dt><dd>Bank of Baroda</dd><dt>Withdrawal Amount</dt><dd>₹5,000</dd></dl></div></div><div class="scrim c"><div class="dlg" style="text-align:center;justify-items:center"><div class="fp">☝</div><b>Place the beneficiary\'s finger on the device</b><p class="muted" style="font-size:12px">Geeta Devi · Treasurer</p><div class="bar" style="width:100%"><i style="width:62%"></i></div><small class="muted">Capturing… quality 62%</small></div></div>')
add('H05', 'SHG Services', 'SHG withdrawal – success', SB + '''<div class="view"><div class="rh ok" style="text-align:center;justify-items:center"><span style="font-size:40px">✔</span><b>SHG-Bank Withdraw Successful</b><span class="amt">₹5,000</span><small>02/12/2026 · 12:11 PM</small><small style="background:rgba(255,255,255,.2);padding:4px 10px;border-radius:8px">Hand over ₹5,000 cash to the beneficiary</small></div>
  <div class="pad"><dl class="kv"><dt>SHG</dt><dd>Lakshmi Mahila SHG</dd><dt>Beneficiary</dt><dd>Geeta Devi</dd><dt>Bank</dt><dd>Bank of Baroda</dd><dt>Account Number</dt><dd>XXXX XXXX 1173 46</dd><dt>Available Balance</dt><dd>₹38,215.40</dd><dt>RRN</dt><dd>633612047731</dd></dl>
  <div class="share"><div><i>⤴</i>Share</div><div><i>⎙</i>Print</div><div><i>✆</i>WhatsApp</div><div><i>⤓</i>Download</div></div></div></div><div class="foot"><button class="abtn" style="width:100%;background:#293897">Back to Home</button></div>''')

EXTRA = '''
.aeps{font:900 10px var(--a-font);color:#293897;border:1px solid #c9cedb;border-radius:4px;padding:1px 4px;margin-left:auto;margin-right:8px}
.sec .h .lnk{margin-left:auto}
.splash{flex:1;display:grid;place-items:center;background:#fff}
.wel{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;padding:20px;gap:10px}
.wel h3{margin:0;font:800 19px/1.3 var(--a-font)}.wel p{margin:0;font-size:12.5px}
.welart{width:200px;height:200px;border-radius:50%;background:radial-gradient(circle,#fff1dc,#ffe0e0);display:grid;place-items:center}
.welcircle{width:110px;height:110px;border-radius:50%;background:var(--a-grad);color:#fff;font:800 54px var(--a-font);display:grid;place-items:center;box-shadow:0 10px 30px rgba(227,38,45,.3)}
.wdots{display:flex;gap:6px}.wdots i{width:7px;height:7px;border-radius:50%;background:#d5d9e6}.wdots i.on{width:20px;border-radius:4px;background:var(--a-red)}
.pcard{display:flex;gap:10px;border:1px solid var(--a-line);border-radius:14px;padding:10px 12px}.pcard span{font-size:16px}.pcard b{display:block;font-size:13px}.pcard small{color:var(--a-muted);font-size:11px;line-height:1.35;display:block}
.chk{display:flex;gap:8px;align-items:center;font-size:11.5px;color:var(--a-muted)}.cb{width:18px;height:18px;border-radius:4px;background:#293897;color:#fff;display:grid;place-items:center;font-size:11px;flex:none}
.or{display:flex;align-items:center;gap:10px;color:var(--a-muted);font-size:11px}.or:before,.or:after{content:"";flex:1;height:1px;background:var(--a-line)}
.pins{display:flex;gap:12px}.pins i{width:46px;height:50px;border:1.5px solid #c9cedb;border-radius:10px;display:grid;place-items:center;font:900 26px var(--a-font);font-style:normal}.pins i:nth-child(4){border-color:#293897}
.kpad{display:grid;grid-template-columns:repeat(3,1fr);background:#eef0f5;padding:6px;gap:6px;flex:none}.kpad b{background:#fff;border-radius:8px;text-align:center;padding:9px 0;font-size:17px}.kpad b:nth-child(10){background:transparent}
.chips{display:flex;gap:6px;padding:4px 14px 8px;overflow:hidden}.chips span{border:1px solid var(--a-line);border-radius:999px;padding:5px 11px;font-size:11.5px;font-weight:700;white-space:nowrap}.chips .on{background:#293897;color:#fff;border-color:#293897}
.hrow{display:flex;justify-content:space-between;gap:10px;padding:10px 14px;border-bottom:1px solid var(--a-line)}.hrow b{display:block;font-size:13px}.hrow small{display:block;font-size:11px;color:var(--a-muted)}
.okc{color:#009a51!important;font-weight:700;font-size:11px}.pdc{color:#c98500!important;font-weight:700}
.bbar{background:#293897;color:#fff;display:flex;align-items:center;gap:12px;padding:12px 14px;font:700 16px var(--a-font);flex:none}.barr{font-size:20px}
.row2{display:flex;justify-content:space-between;align-items:center}
.htu{border:1px solid var(--a-line);border-radius:999px;padding:4px 10px;font-size:11px;color:#293897;font-weight:700}
.cust{display:flex;gap:10px;align-items:center;background:var(--a-soft);border-radius:12px;padding:10px 12px}.cust>span:first-child{font-size:18px}.cust div{flex:1;display:grid}.cust b{font-size:13.5px}
.fld.amt input{font-size:22px;font-weight:800}
.qa{display:flex;gap:8px}.qa span{flex:1;text-align:center;border:1px solid #c9cedb;border-radius:999px;padding:7px 0;font-weight:700;font-size:12.5px}.qa .on{border-color:#293897;color:#293897;background:#eef0fb}
.notebox{background:#fff7e3;border-radius:10px;padding:10px 12px;font-size:12px;line-height:1.5}
.cam{background:#111;justify-content:flex-start;gap:30px}
.scanbox2{position:relative;width:220px;height:220px;margin:20px auto 0;background:#fff;padding:14px;border-radius:6px}.scanbox2 svg{width:100%;height:100%}
.scanbox2 i{position:absolute;width:34px;height:34px;border:4px solid #3fcf8b}.c1{left:-10px;top:-10px;border-right:0!important;border-bottom:0!important}.c2{right:-10px;top:-10px;border-left:0!important;border-bottom:0!important}.c3{left:-10px;bottom:-10px;border-right:0!important;border-top:0!important}.c4{right:-10px;bottom:-10px;border-left:0!important;border-top:0!important}
.laser{position:absolute;left:8px;right:8px;top:46%;height:2px;background:#e3262d;box-shadow:0 0 10px #e3262d}
.kpis{display:grid;grid-template-columns:repeat(3,1fr);gap:8px}.kpis div{background:var(--a-soft);border-radius:12px;padding:10px;display:grid}.kpis small{font-size:10px;color:var(--a-muted)}.kpis b{font-size:18px}
.growcard{background:linear-gradient(120deg,#eef0fb,#fde9ea);border-radius:14px;padding:12px;display:grid;gap:4px;justify-items:start}.growcard small{font-size:11.5px;color:var(--a-muted)}
.spk{margin:20px auto 6px;width:120px;height:120px;border-radius:28px;background:#1b1e2b;color:#fff;font-size:44px;display:grid;place-items:center;position:relative}.spk span{position:absolute;right:-8px;top:-8px;background:var(--a-red);font:800 16px var(--a-font);width:32px;height:32px;border-radius:50%;display:grid;place-items:center}
.steps{display:grid;gap:8px;text-align:left}.steps div{display:flex;gap:10px;align-items:center;font-size:12.5px;border:1px solid var(--a-line);border-radius:12px;padding:9px 12px}.steps i{font-style:normal;width:22px;height:22px;border-radius:50%;background:#293897;color:#fff;display:grid;place-items:center;font-size:11px;font-weight:800;flex:none}
.biz{display:grid;grid-template-columns:1fr 1fr;gap:8px}.biz div{border:1px solid var(--a-line);border-radius:12px;padding:10px;display:grid}.biz small{font-size:10.5px;color:var(--a-muted)}.biz b{font-size:18px}
.limit{display:flex;align-items:center;gap:8px;font-size:11px;color:var(--a-muted)}
.bar{flex:1;height:6px;background:#e7e9f2;border-radius:3px;overflow:hidden}.bar i{display:block;height:100%;background:var(--a-grad)}
.qrcard{border:1px solid var(--a-line);border-radius:16px;padding:12px;display:grid;justify-items:center;gap:6px;text-align:center}
.qrb{width:150px;aspect-ratio:1;background:#fff;padding:8px;border:1px solid var(--a-line);border-radius:10px}.qrb svg{width:100%;height:100%;display:block}
.timer{background:#fff3c4;color:#7a5200;border-radius:999px;padding:5px 12px;font-weight:700;font-size:12px}
.stand{background:linear-gradient(160deg,#2c3a98,#7a2f6f 60%,#e3262d);color:#fff;border-radius:18px;padding:14px 18px 16px;display:grid;justify-items:center;gap:8px;width:230px}.stand .qrb{border:0}
.docs{margin:0;padding-left:18px;font-size:12px;columns:1;line-height:1.6}
.banks{display:grid;grid-template-columns:repeat(6,1fr);gap:6px}.banks span{border:1px solid var(--a-line);border-radius:10px;padding:9px 0;text-align:center;font:800 10.5px var(--a-font);color:#293897}
.seg2{display:grid;grid-template-columns:1fr 1fr;background:var(--a-soft);border-radius:10px;padding:3px}.seg2 span{text-align:center;padding:8px 0;font-weight:700;font-size:12px;border-radius:8px;color:var(--a-muted)}.seg2 .on{background:#fff;color:#293897;box-shadow:0 1px 4px rgba(0,0,0,.1)}
.voice{display:flex;gap:8px;align-items:center;border:1px solid var(--a-line);border-radius:12px;padding:8px 10px}.voice b{display:block;font-size:12px}.voice small{font-size:10.5px}
.yn{display:flex;border:1px solid var(--a-line);border-radius:8px;overflow:hidden}.yn i{font-style:normal;font-size:11px;font-weight:700;padding:4px 9px}.yn .on{background:#293897;color:#fff}
.bens{display:grid;gap:8px}.bens label{display:flex;gap:10px;align-items:center;border:1px solid var(--a-line);border-radius:12px;padding:10px}.bens b{display:block;font-size:12.5px}.bens small{font-size:11px}
.rb{width:18px;height:18px;border-radius:50%;border:2px solid #9aa0b5;flex:none}.rb.on{border:5px solid #293897}
.fp{width:90px;height:90px;border-radius:50%;background:#eef0fb;display:grid;place-items:center;font-size:44px;color:#293897;box-shadow:0 0 0 8px rgba(41,56,151,.08)}
.board{display:flex;flex-wrap:wrap;gap:26px;padding:20px;background:#e9ebf2}
.cell{display:grid;gap:6px;font:600 12px system-ui}
'''

phones = ''.join(f'<div class="cell" id="{i}"><div class="phone"><div class="scr">{h}</div></div><span>{i} · {m} — {t}</span></div>' for i, m, t, h in S)
html = f'''<!DOCTYPE html><html lang="en" data-theme="light"><head><meta charset="utf-8"><title>Spice Money screen pack</title>
<link href="https://fonts.googleapis.com/css2?family=Manrope:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>{css}{EXTRA}</style></head><body style="margin:0"><div class="board">{phones}</div>
<script>document.querySelectorAll('[data-scroll="gov"]').forEach(v=>{{const g=[...v.querySelectorAll('.sec')].find(s=>s.textContent.includes('Government'));v.scrollTop=g.offsetTop-120;}});
document.querySelectorAll('.cell .view.homev').forEach(v=>{{if(v.closest('#D03')||v.closest('#G02')||v.closest('#G03'))v.scrollTop=v.scrollHeight;}});</script></body></html>'''
open(W + 'pack/screenpack.html', 'w').write(html)
json.dump([[i, m, t] for i, m, t, h in S], open(W + 'pack/index.json', 'w'), indent=1)
print(len(S), 'screens', len(html))
