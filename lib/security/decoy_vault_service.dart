import 'package:hive_flutter/hive_flutter.dart';

enum VaultType { real, decoy, invalid }

class DecoyVaultService {
  // التحقق من نوع الرمز المدخل وإرجاع حالة العرض
  static VaultType verifyPin(String enteredPin) {
    var settingsBox = Hive.box('settings_box');

    // جلب الرمز الحقيقي والوهمي المحدث من صندوق الإعدادات (مع استخدام القيم الافتراضية إن لمط وجد)
    String realPin = settingsBox.get('real_pin', defaultValue: '1234');
    String decoyPin = settingsBox.get('decoy_pin', defaultValue: '0000');

    if (enteredPin == realPin) {
      return VaultType.real; // إظهار الملاحظات الحقيقية
    } else if (enteredPin == decoyPin) {
      return VaultType.decoy; // إظهار الملاحظات الوهمية الفارغة
    } else {
      return VaultType.invalid; // رمز خاطئ
    }
  }
}