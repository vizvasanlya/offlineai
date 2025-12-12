import 'dart:io';

class DeviceChecker {
  static Future<double> getDeviceRamGB() async {
    // SIMPLE VERSION FOR NOW (4 GB default)
    // Later replaced with platform channel for real RAM
    return 4.0; 
  }

  static Future<double> getFreeStorageGB() async {
    var stat = await Directory('/storage/emulated/0').stat();
    // Placeholder - replaced later with native call
    return 10.0;
  }

  static Future<String> getModelCompatibility(double modelMinRam) async {
    double ram = await getDeviceRamGB();
    if (ram >= modelMinRam + 1) return "compatible";
    if (ram >= modelMinRam) return "slow";
    return "not_supported";
  }
}
