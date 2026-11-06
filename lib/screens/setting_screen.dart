import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:local_auth/local_auth.dart';
import 'change_pin_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
final LocalAuthentication _auth = LocalAuthentication();
bool _isBiometricEnabled = false;
String _selectedLanguage = 'العربية';

// قائمة اللغات المدعومة الموسعة
final List<String> _supportedLanguages = [
'العربية',
'English',
'Türkçe',
'Français',
'Español',
'Deutsch',
];

@override
void initState() {
super.initState();
_loadSettings();
}

// تحميل الإعدادات المحفوظة مسبقاً
void _loadSettings() {
var settingsBox = Hive.box('settings_box');
setState(() {
_isBiometricEnabled = settingsBox.get('biometric_enabled', defaultValue: false);
_selectedLanguage = settingsBox.get('app_language', defaultValue: 'العربية');
});
}

// تفعيل أو تعطيل البصمة الحيوية
Future<void> _toggleBiometric(bool value) async {
bool authenticated = false;
try {
if (value) {
bool canCheckBiometrics = await _auth.canCheckBiometrics;
bool isSupported = await _auth.isDeviceSupported();

if (canCheckBiometrics && isSupported) {
authenticated = await _auth.authenticate(
localizedReason: 'يرجى تأكيد بصمة الإصبع أو الوجه لتفعيلها',
options: const AuthenticationOptions(
biometricOnly: true,
stickyAuth: true,
),
);
} else {
  if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('البصمة غير متوفرة على هذا الجهاز!'), backgroundColor: Colors.orange),
);
return;
}
}

if (authenticated || !value) {
var settingsBox = Hive.box('settings_box');
await settingsBox.put('biometric_enabled', value);
setState(() {
_isBiometricEnabled = value;
});
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(value ? 'تم تفعيل بصمة الإصبع/الوجه بنجاح' : 'تم إلغاء تفعيل البصمة'),
backgroundColor: Colors.teal,
),
);
}
} catch (e) {
debugPrint(e.toString());
}
}

// تغيير لغة التطبيق وحفظها
void _changeLanguage(String? newLang) async {
if (newLang != null) {
var settingsBox = Hive.box('settings_box');
await settingsBox.put('app_language', newLang);
setState(() {
_selectedLanguage = newLang;
});
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('تم تغيير لغة التطبيق إلى $newLang'), backgroundColor: Colors.teal),
);
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: const Color(0xFF121212),
appBar: AppBar(
title: const Text('إعدادات الأمان والتطبيق', style: TextStyle(color: Colors.white)),
backgroundColor: const Color(0xFF1E1E1E),
iconTheme: const IconThemeData(color: Colors.tealAccent),
),
body: ListView(
padding: const EdgeInsets.all(16.0),
children: [
// قسم الأمان والرموز
const Text('إعدادات الرمز السري', style: TextStyle(color: Colors.tealAccent, fontSize: 16, fontWeight: FontWeight.bold)),
const SizedBox(height: 10),
ListTile(
tileColor: const Color(0xFF1E1E1E),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
leading: const Icon(Icons.lock, color: Colors.tealAccent),
title: const Text('تغيير الرمز الحقيقي', style: TextStyle(color: Colors.white)),
  trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ChangePinScreen(isDecoyPin: false)),
    );
  },
),
  const SizedBox(height: 10),
  ListTile(
    tileColor: const Color(0xFF1E1E1E),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    leading: const Icon(Icons.security, color: Colors.orangeAccent),
    title: const Text('تغيير الرمز الوهمي (Decoy)', style: TextStyle(color: Colors.white)),
    trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ChangePinScreen(isDecoyPin: true)),
      );
    },
  ),
  const SizedBox(height: 25),

  // قسم المصادقة الحيوية (البصمة والوجه)
  const Text('المصادقة الحيوية', style: TextStyle(color: Colors.tealAccent, fontSize: 16, fontWeight: FontWeight.bold)),
  const SizedBox(height: 10),
  SwitchListTile(
    tileColor: const Color(0xFF1E1E1E),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    secondary: const Icon(Icons.fingerprint, color: Colors.tealAccent),
    title: const Text('فتح التطبيق ببصمة الإصبع أو الوجه', style: TextStyle(color: Colors.white)),
    value: _isBiometricEnabled,
    activeThumbColor: Colors.tealAccent,
    onChanged: _toggleBiometric,
  ),
  const SizedBox(height: 25),

  // قسم اللغة (مع خيارات اللغات الموسعة)
  const Text('لغة التطبيق', style: TextStyle(color: Colors.tealAccent, fontSize: 16, fontWeight: FontWeight.bold)),
  const SizedBox(height: 10),
  Container(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      color: const Color(0xFF1E1E1E),
      borderRadius: BorderRadius.circular(12),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: _selectedLanguage,
        dropdownColor: const Color(0xFF1E1E1E),
        icon: const Icon(Icons.arrow_drop_down, color: Colors.tealAccent),
        items: _supportedLanguages.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(value, style: const TextStyle(color: Colors.white)),
          );
        }).toList(),
        onChanged: _changeLanguage,
      ),
    ),
  ),
],
),
);
}
}