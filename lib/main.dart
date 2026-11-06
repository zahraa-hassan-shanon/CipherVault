import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:local_auth/local_auth.dart';
import 'security/security_lifecycle_observer.dart';
import 'screens/add_note_screen.dart'; // استدعاء شاشة إضافة الملاحظات الجديدة
import 'screens/lock_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // تهيئة Hive للعمل مع فلاتر وتمكين الاستماع للتغييرات الحية
  await Hive.initFlutter();
  await Hive.openBox('secure_notes');
  await Hive.openBox('settings_box');

  runApp(const SecureNotesApp());
}

class SecureNotesApp extends StatelessWidget {
  const SecureNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SecureNotes Vault Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const LockScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
late final SecurityLifecycleObserver _securityObserver;
final LocalAuthentication _localAuth = LocalAuthentication();

bool _isLocked = true;
int _failedAttempts = 0;
final int _maxAllowedAttempts = 3;
final TextEditingController _pinController = TextEditingController();

final String _correctPin = "1234";
final String _decoyPin = "0000";
bool _isDecoyMode = false;

@override
void initState() {
super.initState();

_securityObserver = SecurityLifecycleObserver(
onLockRequired: () {
setState(() {
_isLocked = true;
_pinController.clear();
});
},
);
WidgetsBinding.instance.addObserver(_securityObserver);

_authenticateWithBiometrics();
}

@override
void dispose() {
_pinController.dispose();
WidgetsBinding.instance.removeObserver(_securityObserver);
super.dispose();
}

Future<void> _authenticateWithBiometrics() async {
try {
bool canCheck = await _localAuth.canCheckBiometrics;
bool isSupported = await _localAuth.isDeviceSupported();

if (canCheck && isSupported) {
bool authenticated = await _localAuth.authenticate(
localizedReason: 'يرجى استخدام البصمة لفتح تطبيق الملاحظات الآمنة',
options: const AuthenticationOptions(
stickyAuth: true,
biometricOnly: true,
),
);

if (authenticated) {
setState(() {
_isLocked = false;
_failedAttempts = 0;
_isDecoyMode = false;
_pinController.clear();
});
}
}
} catch (_) {
// معالجة صامتة لتجنب استخدام print
}
}

void _verifyPin() {
String input = _pinController.text;

if (input == _correctPin) {
setState(() {
_isLocked = false;
_failedAttempts = 0;
_isDecoyMode = false;
_pinController.clear();
});
} else if (input == _decoyPin) {
setState(() {
_isLocked = false;
_failedAttempts = 0;
_isDecoyMode = true;
_pinController.clear();
});
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('تم فتح مساحة العمل المؤقتة')),
);
} else {
setState(() {
_failedAttempts++;
_pinController.clear();
});

if (_failedAttempts >= _maxAllowedAttempts) {
_wipeSecureData();
} else {
int remaining = _maxAllowedAttempts - _failedAttempts;
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('رمز خاطئ! المحاولات المتبقية: $remaining'), backgroundColor: Colors.orange),
);
}
}
}

Future<void> _wipeSecureData() async {
try {
if (Hive.isBoxOpen('secure_notes')) {
await Hive.box('secure_notes').clear();
}
} catch (_) {}
if (!mounted) return;
showDialog(
context: context,
barrierDismissible: false,
builder: (context) => AlertDialog(
title: const Text('⚠️ تنبيه أمني خطير'),
content: const Text('تم إدخال رمز خاطئ 3 مرات! تم مسح كافة البيانات المشفرة حفاظاً على خصوصيتك.'),
actions: [
TextButton(
onPressed: () {
Navigator.of(context).pop();
setState(() {
_failedAttempts = 0;
});
},
child: const Text('موافق'),
),
],
),
);
}

void _copySensitiveData(String text) {
Clipboard.setData(ClipboardData(text: text));
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('تم النسخ! سيتم مسح الحافظة تلقائياً بعد 30 ثانية لأمانك.')),
);

Future.delayed(const Duration(seconds: 30), () {
Clipboard.setData(const ClipboardData(text: ''));
});
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: Text(_isDecoyMode ? 'SecureNotes (وضع الخداع)' : 'SecureNotes Vault Pro'),
backgroundColor: _isDecoyMode ? Colors.grey[850] : Colors.deepPurple,
),
body: Stack(
children: [
// عرض الملاحظات المخزنة بشكل حي وتفاعلي من Hive
ValueListenableBuilder(
valueListenable: Hive.box('secure_notes').listenable(),
builder: (context, Box box, _) {
if (box.values.isEmpty) {
return Center(
child: Padding(
padding: const EdgeInsets.all(20.0),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Icon(
_isDecoyMode ? Icons.note_outlined : Icons.lock_open,
size: 80,
color: _isDecoyMode ? Colors.grey : Colors.deepPurple,
),
const SizedBox(height: 16),
Text(
_isDecoyMode
? 'لا توجد ملاحظات سرية هنا (وضع حماية الأسرار).'
: 'مرحباً بك في بيئة الملاحظات المشفرة الفلكية!\nلا توجد ملاحظات محفوظة بعد. اضغط على زر (+) لإضافة أول ملاحظة.',
style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
textAlign: TextAlign.center,
),
const SizedBox(height: 30),
ElevatedButton.icon(
onPressed: () => _copySensitiveData("ملاحظة سرية للغاية: المفتاح السري 9876"),
icon: const Icon(Icons.copy),
label: const Text('تجربة نسخ ملاحظة بحماية الحافظة'),
),
const SizedBox(height: 15),
ElevatedButton(
onPressed: () {
setState(() {
_isLocked = true;
});
},
child: const Text('قفل الجلسة يدوياً'),
),
],
),
),
);
}

return Column(
children: [
Padding(
padding: const EdgeInsets.all(12.0),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
const Text(
'الملاحظات المشفرة المخزنة:',
style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
),
ElevatedButton(
onPressed: () {
setState(() {
_isLocked = true;
});
},
child: const Text('قفل الجلسة'),
),
],
),
),
Expanded(
child: ListView.builder(
padding: const EdgeInsets.symmetric(horizontal: 16),
itemCount: box.length,
itemBuilder: (context, index) {
final note = box.getAt(index) as Map;
return Card(
elevation: 4,
margin: const EdgeInsets.only(bottom: 12),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12),
),
child: ListTile(
title: Text(
note['title'] ?? '',
style: const TextStyle(fontWeight: FontWeight.bold),
),
subtitle: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const SizedBox(height: 4),
Text(
note['content'] ?? '',
maxLines: 2,
overflow: TextOverflow.ellipsis,
),
const SizedBox(height: 4),
Text(
note['date']?.toString().substring(0, 16) ?? '',
style: const TextStyle(fontSize: 11, color: Colors.grey),
),
],
),
trailing: IconButton(
icon: const Icon(Icons.delete, color: Colors.redAccent),
onPressed: () {
box.deleteAt(index);
},
),
),
);
},
),
),
],
);
},
),

// شاشة القفل الأمني (تظهر فوق المحتوى عند تفعيل القفل)
if (_isLocked)
Container(
color: Colors.black.withAlpha((0.96 * 255).toInt()),
padding: const EdgeInsets.all(24.0),
child: Center(
child: SingleChildScrollView(
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
const Icon(Icons.security, size: 90, color: Colors.white),
const SizedBox(height: 20),
const Text(
'التطبيق مقفل لحماية بياناتك',
style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
),
const SizedBox(height: 8),
Text(
'المحاولات المتبقية قبل مسح البيانات: ${_maxAllowedAttempts - _failedAttempts}',
style: const TextStyle(color: Colors.redAccent, fontSize: 14),
),
const SizedBox(height: 30),
TextField(
controller: _pinController,
  obscureText: true,
  keyboardType: TextInputType.number,
  style: const TextStyle(color: Colors.white, fontSize: 22, letterSpacing: 8),
  textAlign: TextAlign.center,
  decoration: InputDecoration(
    hintText: 'أدخل الرمز (1234)',
    hintStyle: const TextStyle(color: Colors.white38, letterSpacing: 0, fontSize: 16),
    enabledBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: Colors.white54),
      borderRadius: BorderRadius.circular(12),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: Colors.deepPurpleAccent),
      borderRadius: BorderRadius.circular(12),
    ),
  ),
),
  const SizedBox(height: 20),
  Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      ElevatedButton.icon(
        onPressed: _verifyPin,
        icon: const Icon(Icons.key),
        label: const Text('تأكيد الرمز'),
      ),
      const SizedBox(width: 12),
      IconButton(
        onPressed: _authenticateWithBiometrics,
        icon: const Icon(Icons.fingerprint, size: 36, color: Colors.white),
        tooltip: 'فتح بالبصمة',
      ),
    ],
  ),
],
),
),
),
),
],
),
  // زر إضافة ملاحظة جديدة (يختفي تماماً طالما أن التطبيق مقفل)
  floatingActionButton: _isLocked
      ? null
      : FloatingActionButton(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) =>const AddNoteScreen()),
      );
    },
    backgroundColor: _isDecoyMode ? Colors.grey[850] : Colors.deepPurple,
    tooltip: 'إضافة ملاحظة جديدة',
    child: const Icon(Icons.add, color: Colors.white),
  ),
);
}
}