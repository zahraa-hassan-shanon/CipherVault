import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:local_auth/local_auth.dart';
import '../security/backup_service.dart';
import 'change_pin_screen.dart';
import 'app_translations.dart';

class SettingsScreen extends StatefulWidget {
const SettingsScreen({super.key});

@override
State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
final LocalAuthentication auth = LocalAuthentication();
final List<String> _supportedLanguages = ['العربية', 'English'];

Future<void> _toggleBiometric(bool value) async {
try {
bool didAuthenticate = false;

if (value) {
final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
final bool canAuthenticate = canAuthenticateWithBiometrics || await auth.isDeviceSupported();

if (!canAuthenticate) {
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(AppTranslations.tr('bio_not_supported')),
backgroundColor: Colors.redAccent,
),
);
return;
}

didAuthenticate = await auth.authenticate(
localizedReason: AppTranslations.tr('bio_reason'),
options: const AuthenticationOptions(biometricOnly: true),
);
} else {
didAuthenticate = true;
}

if (didAuthenticate) {
var settingsBox = Hive.box('settings_box');
await settingsBox.put('biometric_enabled', value);
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(
value
? AppTranslations.tr('bio_enabled_msg')
    : AppTranslations.tr('bio_disabled_msg'),
),
backgroundColor: Colors.teal,
),
);
}
} catch (e) {
debugPrint(e.toString());
}
}

Future<void> _changeLanguage(String? newLang) async {
if (newLang != null) {
var settingsBox = Hive.box('settings_box');
await settingsBox.put('app_language', newLang);
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(AppTranslations.tr('lang_changed')),
backgroundColor: Colors.teal,
),
);
}
}

void _showExportBackupDialog() {
final passController = TextEditingController();
showDialog(
context: context,
builder: (ctx) => AlertDialog(
backgroundColor: const Color(0xFF1E1E1E),
title: Text(
AppTranslations.tr('export_dialog_title'),
style: const TextStyle(color: Colors.white, fontSize: 18),
),
content: Column(
mainAxisSize: MainAxisSize.min,
children: [
Text(
AppTranslations.tr('export_dialog_desc'),
style: const TextStyle(color: Colors.grey, fontSize: 13),
),
const SizedBox(height: 12),
TextField(
controller: passController,
obscureText: true,
style: const TextStyle(color: Colors.white),
decoration: InputDecoration(
hintText: AppTranslations.tr('backup_pass_hint'),
hintStyle: const TextStyle(color: Colors.grey),
filled: true,
fillColor: const Color(0xFF121212),
border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
),
),
],
),
actions: [
TextButton(
onPressed: () => Navigator.pop(ctx),
child: Text(AppTranslations.tr('cancel')),
),
ElevatedButton(
style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
onPressed: () async {
if (passController.text.trim().length < 4) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text(AppTranslations.tr('pass_min_4'))),
);
return;
}
try {
final backupCode = await BackupService.createEncryptedBackup(passController.text.trim());
await Clipboard.setData(ClipboardData(text: backupCode));
if (!mounted) return;
Navigator.pop(ctx);
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(AppTranslations.tr('backup_copied_msg')),
backgroundColor: Colors.teal,
duration: const Duration(seconds: 5),
),
);
} catch (e) {
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(AppTranslations.tr('export_error')),
backgroundColor: Colors.redAccent,
),
);
}
},
child: Text(
AppTranslations.tr('encrypt_copy'),
style: const TextStyle(color: Colors.white),
),
),
],
),
);
}

void _showRestoreBackupDialog() {
final backupController = TextEditingController();
final passController = TextEditingController();
showDialog(
context: context,
builder: (ctx) => AlertDialog(
backgroundColor: const Color(0xFF1E1E1E),
title: Text(
AppTranslations.tr('restore_dialog_title'),
style: const TextStyle(color: Colors.white, fontSize: 18),
),
content: Column(
mainAxisSize: MainAxisSize.min,
children: [
TextField(
controller: backupController,
maxLines: 3,
style: const TextStyle(color: Colors.white, fontSize: 12),
decoration: InputDecoration(
hintText: AppTranslations.tr('paste_backup_hint'),
hintStyle: const TextStyle(color: Colors.grey),
filled: true,
fillColor: const Color(0xFF121212),
border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
),
),
const SizedBox(height: 12),
TextField(
controller: passController,
obscureText: true,
style: const TextStyle(color: Colors.white),
decoration: InputDecoration(
hintText: AppTranslations.tr('backup_pass_hint'),
hintStyle: const TextStyle(color: Colors.grey),
filled: true,
fillColor: const Color(0xFF121212),
border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
),
),
],
),
actions: [
TextButton(
onPressed: () => Navigator.pop(ctx),
child: Text(AppTranslations.tr('cancel')),
),
ElevatedButton(
style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
onPressed: () async {
try {
final count = await BackupService.restoreEncryptedBackup(
backupController.text,
passController.text.trim(),
);
if (!mounted) return;
Navigator.pop(ctx);
final isAr = Hive.box('settings_box').get('app_language', defaultValue: 'العربية') == 'العربية';
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(isAr ? 'تم استرجاع $count ملاحظة بنجاح!' : 'Successfully restored $count notes!'),
backgroundColor: Colors.teal,
),
);
} catch (e) {
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(AppTranslations.tr('restore_failed')),
backgroundColor: Colors.redAccent,
),
);
}
},
child: Text(
AppTranslations.tr('restore_now'),
style: const TextStyle(color: Colors.white),
),
),
],
),
);
}

@override
Widget build(BuildContext context) {
return ValueListenableBuilder(
valueListenable: Hive.box('settings_box').listenable(),
builder: (context, Box settingsBox, _) {
final bool isBiometricEnabled = settingsBox.get('biometric_enabled', defaultValue: false);
final String savedLang = settingsBox.get('app_language', defaultValue: 'العربية');
final String selectedLanguage = _supportedLanguages.contains(savedLang) ? savedLang : 'العربية';

return Scaffold(
backgroundColor: const Color(0xFF121212),
appBar: AppBar(
title: Text(
AppTranslations.tr('title'),
style: const TextStyle(color: Colors.white),
),
backgroundColor: const Color(0xFF1E1E1E),
iconTheme: const IconThemeData(color: Colors.tealAccent),
),
body: ListView(
padding: const EdgeInsets.all(16.0),
children: [
Text(
AppTranslations.tr('pin_settings'),
style: const TextStyle(
color: Colors.tealAccent,
fontSize: 16,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 10),
ListTile(
tileColor: const Color(0xFF1E1E1E),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

leading: const Icon(Icons.lock, color: Colors.tealAccent),
title: Text(
AppTranslations.tr('change_real_pin'),
style: const TextStyle(color: Colors.white),
),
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
title: Text(
AppTranslations.tr('change_decoy_pin'),
style: const TextStyle(color: Colors.white),
),
trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
onTap: () {
Navigator.push(
context,
MaterialPageRoute(builder: (context) => const ChangePinScreen(isDecoyPin: true)),
);
},
),
const SizedBox(height: 25),
Text(
AppTranslations.tr('biometric'),
style: const TextStyle(
color: Colors.tealAccent,
fontSize: 16,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 10),
SwitchListTile(
tileColor: const Color(0xFF1E1E1E),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
secondary: const Icon(Icons.fingerprint, color: Colors.tealAccent),
title: Text(
AppTranslations.tr('enable_biometric'),
style: const TextStyle(color: Colors.white),
),
value: isBiometricEnabled,
activeThumbColor: Colors.tealAccent,
onChanged: _toggleBiometric,
),
const SizedBox(height: 25),
Text(
AppTranslations.tr('app_language'),
style: const TextStyle(
color: Colors.tealAccent,
fontSize: 16,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 10),
Container(
padding: const EdgeInsets.symmetric(horizontal: 16),
decoration: BoxDecoration(
color: const Color(0xFF1E1E1E),
borderRadius: BorderRadius.circular(12),
),
child: DropdownButtonHideUnderline(
child: DropdownButton(
isExpanded: true,
value: selectedLanguage,
dropdownColor: const Color(0xFF1E1E1E),
icon: const Icon(Icons.arrow_drop_down, color: Colors.tealAccent),
items: _supportedLanguages.map((String value) {
return DropdownMenuItem(
value: value,
child: Text(value, style: const TextStyle(color: Colors.white)),
);
}).toList(),
onChanged: _changeLanguage,
),
),
),
const SizedBox(height: 25),
Text(
AppTranslations.tr('backup_section'),
style: const TextStyle(
color: Colors.tealAccent,
fontSize: 16,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 10),
ListTile(
tileColor: const Color(0xFF1E1E1E),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
leading: const Icon(Icons.cloud_upload_outlined, color: Colors.tealAccent),
title: Text(
AppTranslations.tr('export_backup'),
style: const TextStyle(color: Colors.white),
),
subtitle: Text(
AppTranslations.tr('export_backup_sub'),
style: const TextStyle(color: Colors.grey, fontSize: 12),
),
onTap: _showExportBackupDialog,
),
const SizedBox(height: 10),
ListTile(
tileColor: const Color(0xFF1E1E1E),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
leading: const Icon(Icons.restore_page_outlined, color: Colors.amberAccent),
title: Text(
AppTranslations.tr('restore_backup'),
style: const TextStyle(color: Colors.white),
),
subtitle: Text(
AppTranslations.tr('restore_backup_sub'),
style: const TextStyle(color: Colors.grey, fontSize: 12),
),
onTap: _showRestoreBackupDialog,
),
],
),
);
},
);
}
}