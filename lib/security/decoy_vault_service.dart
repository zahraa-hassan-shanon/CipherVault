class DecoyVaultService {
  // الرمز السري الحقيقي والرمز السري الوهمي (Decoy)
  static const String realPin = "1234";
  static const String decoyPin = "0000";

  // التحقق من نوع الرمز المدخل وإرجاع حالة العرض
  static VaultType verifyPin(String enteredPin) {
    if (enteredPin == realPin) {
      return VaultType.real; // إظهار الملاحظات الحقيقية
    } else if (enteredPin == decoyPin) {
      return VaultType.decoy; // إظهار الملاحظات الوهمية الفارغة
    } else {
      return VaultType.invalid; // رمز خاطئ
    }
  }
}

enum VaultType { real, decoy, invalid }