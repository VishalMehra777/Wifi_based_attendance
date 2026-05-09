import 'package:wifi_scan/wifi_scan.dart';

class WifiScanService {
  static const String officeBssid = "30:68:93:88:bf:f4";
  static const int minRssi = -70;

  Future<bool> isInOffice() async {
    final canScan = await WiFiScan.instance.canStartScan();
    if (canScan != CanStartScan.yes) return false;

    await WiFiScan.instance.startScan();

    final results = await WiFiScan.instance.getScannedResults();

    for (final ap in results) {
      if (ap.bssid.toLowerCase() == officeBssid &&
          ap.level >= minRssi) {
        return true;
      }
    }
    return false;
  }
}