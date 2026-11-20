import 'package:hive_flutter/hive_flutter.dart';

enum VaultType { real, decoy, invalid }

class DecoyVaultService {
  static Future<VaultType> verifyPin(String enteredPin) async {
    final settingsBox = Hive.isBoxOpen('settings_box')
        ? Hive.box('settings_box')
        : await Hive.openBox('settings_box');

    String realPin = settingsBox.get('real_pin', defaultValue: '1234');
    String decoyPin = settingsBox.get('decoy_pin', defaultValue: '0000');

    if (enteredPin == realPin) {
      return VaultType.real;
    } else if (enteredPin == decoyPin) {
      return VaultType.decoy;
    } else {
      return VaultType.invalid;
    }
  }
}