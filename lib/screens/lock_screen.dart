import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../security/decoy_vault_service.dart';
import 'notes_screen.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
final TextEditingController _pinController = TextEditingController();
int _failedAttempts = 0; // عداد المحاولات الخاطئة
final int _maxAttempts = 3; // الحد الأقصى للمحاولات

@override
void dispose() {
_pinController.dispose();
super.dispose();
}

void _handleFailedAttempt() {
setState(() {
_failedAttempts++;
});

if (_failedAttempts >= _maxAttempts) {
// إجراء الطوارئ: تجاوز الحد الأقصى (حذف بيانات الصندوق أو قفل نهائي)
_triggerEmergencyProtocol();
} else {
int remaining = _maxAttempts - _failedAttempts;
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text('رمز الـ PIN غير صحيح! المحاولات المتبقية: $remaining'),
backgroundColor: Colors.redAccent,
),
);
_pinController.clear();
}
}

void _triggerEmergencyProtocol() async {
// إفراغ وحذف جميع الملاحظات الحقيقية كإجراء أمني صارم ضد التخمين
try {
var box = Hive.box('secure_notes');
await box.clear();
} catch (_) {}
if (!mounted) return;
showDialog(

context: context,
barrierDismissible: false,
builder: (context) => AlertDialog(
backgroundColor: const Color(0xFF1E1E1E),
title: const Text(
'تنبيه أمني خطير 🚨',
style: TextStyle(color: Colors.redAccent),
),
content: const Text(
'تم تجاوز الحد الأقصى للمحاولات الخاطئة (3 مرات). حرصاً على أمان البيانات، تم مسح محتويات الخزنة.',
style: TextStyle(color: Colors.white70),
),
actions: [
TextButton(
onPressed: () {
Navigator.of(context).pop();
setState(() {
_failedAttempts = 0;
_pinController.clear();
});
},
child: const Text('حسناً', style: TextStyle(color: Colors.tealAccent)),
),
],
),
);
}

void _verifyPin() {
String enteredPin = _pinController.text.trim();
VaultType result = DecoyVaultService.verifyPin(enteredPin);

if (result == VaultType.real) {
// إعادة تعيين المحاولات عند النجاح
_failedAttempts = 0;
Navigator.of(context).pushReplacement(
MaterialPageRoute(builder: (context) => const NotesScreen(isDecoy: false)),
);
} else if (result == VaultType.decoy) {
// إعادة تعيين المحاولات عند النجاح بالرمز الوهمي أيضاً
_failedAttempts = 0;
Navigator.of(context).pushReplacement(
MaterialPageRoute(builder: (context) => const NotesScreen(isDecoy: true)),
);
} else {
// معالجة المحاولة الخاطئة
_handleFailedAttempt();
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: const Color(0xFF121212),
body: Center(
child: Padding(
padding: const EdgeInsets.all(24.0),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
const Icon(
Icons.lock_outline,
size: 80,
color: Colors.tealAccent,
),
const SizedBox(height: 20),
const Text(
'أدخل رمز الأمان للفتح',
style: TextStyle(
color: Colors.white,
fontSize: 20,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 10),
  Text(
    'المحاولات المتبقية: ${_maxAttempts - _failedAttempts}',
    style: const TextStyle(color: Colors.grey, fontSize: 14),
  ),
  const SizedBox(height: 20),
  const Divider(color: Colors.white24, thickness: 1),
  const SizedBox(height: 20),

  // حقل إدخال رمز الـ PIN
  SizedBox(
    width: 250,
    child: TextField(
      controller: _pinController,
      obscureText: true,
      keyboardType: TextInputType.number,
      maxLength: 4,
      textAlign: TextAlign.center,
      style: const TextStyle(
          color: Colors.white, letterSpacing: 8, fontSize: 18),
      decoration: InputDecoration(
        labelText: 'أدخل رمز الـ PIN',
        labelStyle: const TextStyle(
            color: Colors.grey, fontSize: 14),
        counterText: '',
        filled: true,
        fillColor: const Color(0xFF1E1E1E),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.tealAccent),
        ),
      ),
    ),
  ),
  const SizedBox(height: 15),

  // زر تأكيد الـ PIN
  TextButton(
    onPressed: _verifyPin,
    child: const Text(
      'تأكيد الرمز',
      style: TextStyle(color: Colors.tealAccent, fontSize: 16),
    ),
  ),
],
),
),
),
);
}
}