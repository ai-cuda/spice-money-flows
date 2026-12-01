import 'package:flutter/foundation.dart';

/// Demo-only knobs. In the real build these come from config / backend.
class DemoConfig extends ChangeNotifier {
  /// CPV-rejection threshold above which the extra M1 controls apply (configurable per the note).
  int thresholdPct = 50;
  /// Token amount and total CPV fee (configurable per the note).
  int tokenAmount = 99;
  int cpvFee = 499;
  /// Pincode the "live GPS" resolves to on the Shop Location screen.
  String gpsPincode = '273001';
  /// Cohort of the distributor we auto-assign when the lead has no distributor ID.
  bool autoAssignedIsHighRisk = false;
  /// Force the token payment to fail once, to show the retry path.
  bool failPaymentOnce = false;

  void update(void Function(DemoConfig c) f) { f(this); notifyListeners(); }
}

final demo = DemoConfig();

class PincodeInfo {
  const PincodeInfo(this.pincode, this.serviceable, this.district, this.state, this.area);
  final String pincode;
  final bool serviceable;
  final String district, state, area;
}

class Distributor {
  const Distributor(this.id, this.name, this.city, this.cpvRejectionPct);
  final String id, name, city;
  final int cpvRejectionPct; // last 3 months
}

class PaymentFailed implements Exception {
  const PaymentFailed(this.reason);
  final String reason;
}

/// Mocked M1 backend. Swap this class for a real client; screens don't change.
class M1Api {
  static const _lat = Duration(milliseconds: 900);

  // Serviceable pincodes (invented). Anything else is "not serviceable".
  static const _pincodes = <String, PincodeInfo>{
    '273001': PincodeInfo('273001', true, 'Gorakhpur', 'Uttar Pradesh', 'Main Bazaar Road, Golghar'),
    '261001': PincodeInfo('261001', true, 'Sitapur', 'Uttar Pradesh', 'Station Road, Lalbagh'),
    '845401': PincodeInfo('845401', false, 'East Champaran', 'Bihar', 'Chhatauni Chowk, Motihari'),
    '793001': PincodeInfo('793001', false, 'East Khasi Hills', 'Meghalaya', 'Police Bazar, Shillong'),
  };

  // Distributor CPV-rejection table (region x distributor, refreshed by batch in the real build).
  static const distributors = <String, Distributor>{
    'SMD40217': Distributor('SMD40217', 'Shree Balaji Enterprises', 'Gorakhpur', 62),
    'SMD10388': Distributor('SMD10388', 'Maa Vaishno Traders', 'Sitapur', 31),
  };

  /// Auto-assigns the nearest distributor when the lead has no ID (demo: fixed pick).
  Future<Distributor> autoAssignDistributor() async {
    await Future.delayed(_lat);
    return demo.autoAssignedIsHighRisk
        ? const Distributor('SMD52904', 'Ganpati Distributors', 'Gorakhpur', 58)
        : const Distributor('SMD33170', 'Shiv Shakti Agencies', 'Gorakhpur', 24);
  }

  String _ref() => '63${(DateTime.now().microsecondsSinceEpoch % 10000000000).toString().padLeft(10, '4')}';

  Future<String> pennyDropRef() async { await Future.delayed(const Duration(milliseconds: 2600)); return _ref(); }

  Future<void> sendOtp(String mobile) => Future.delayed(_lat);
  Future<bool> verifyOtp(String otp) async { await Future.delayed(_lat); return otp.length == 6; }

  Future<Distributor?> lookupDistributor(String id) async {
    await Future.delayed(_lat);
    return distributors[id.trim().toUpperCase()];
  }

  Future<PincodeInfo> checkPincode(String pin) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    return _pincodes[pin] ?? PincodeInfo(pin, false, 'Unknown district', '', 'Pincode $pin');
  }

  Future<void> uploadShopPhoto() => Future.delayed(const Duration(milliseconds: 1400));
  Future<void> submitShop() => Future.delayed(_lat);
  Future<void> confirmPan() => Future.delayed(_lat);
  Future<void> verifyAadhaar() => Future.delayed(const Duration(milliseconds: 1500));
  Future<void> pennyDrop() => Future.delayed(const Duration(milliseconds: 1800));

  bool _failedOnce = false;
  Future<String> payToken(int amount) async {
    await Future.delayed(const Duration(milliseconds: 2600));
    if (demo.failPaymentOnce && !_failedOnce) { _failedOnce = true; throw PaymentFailed(hindiMsg ? 'आपके बैंक ने भुगतान मना कर दिया। कोई पैसा नहीं कटा।' : 'Payment declined by your bank. No money was taken.'); }
    return _ref();
  }

  Future<String> finalSubmit() async { await Future.delayed(_lat); return 'SM-M1-${260400 + DateTime.now().second}'; }
  Future<void> bookSlot(DateTime day, String window) => Future.delayed(_lat);
}

final api = M1Api();

bool get hindiMsg => hindiFlag();
bool Function() hindiFlag = () => false;

/// Everything the lead has entered so far.
class Lead extends ChangeNotifier {
  String mobile = '';
  Distributor? distributor;
  bool knowsDistributor = false;
  bool autoAssigned = false;
  String? photoPath; // real camera capture, when available
  String? pennyRef;
  PincodeInfo? shop;
  String shopNo = 'Shop 12, Ward 7';
  bool photoTaken = false;
  bool panDone = false, aadhaarDone = false, bankDone = false;
  String? tokenRef;
  String? applicationNo;
  DateTime? slotDay;
  String? slotWindow;

  /// High-rejection cohort: distributor's CPV rejection above the configured threshold.
  bool get highRisk {
    final d = distributor;
    if (d == null) return demo.autoAssignedIsHighRisk;
    return d.cpvRejectionPct > demo.thresholdPct;
  }

  int get totalSteps => highRisk ? 5 : 4;

  void reset() {
    mobile = ''; distributor = null; knowsDistributor = false; autoAssigned = false; photoPath = null; pennyRef = null; shop = null; photoTaken = false;
    panDone = aadhaarDone = bankDone = false; tokenRef = null; applicationNo = null; slotDay = null; slotWindow = null;
    _changed();
  }
  void _changed() => notifyListeners();
  void touch() => _changed();
}

final lead = Lead();
