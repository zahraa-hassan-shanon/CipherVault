import 'dart:ui';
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

// ألوان الهوية البصرية الموحدة للتطبيق
static const Color _bgColor = Color(0xFF0E1311);
static const Color _cardColor = Color(0xFF1A221F);
static const Color _accentColor = Color(0xFF4ADE80);

Future<void> _toggleBiometric(bool value) async {
try {
bool didAuthenticate = false;

if (value) {
final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
final bool canAuthenticate =
canAuthenticateWithBiometrics || await auth.isDeviceSupported();

if (!canAuthenticate) {
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(AppTranslations.tr('bio_not_supported')),
backgroundColor: const Color(0xFFEF4444),
behavior: SnackBarBehavior.floating,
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
backgroundColor: const Color(0xFF15803D),
behavior: SnackBarBehavior.floating,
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
backgroundColor: const Color(0xFF15803D),
behavior: SnackBarBehavior.floating,
),
);
}
}

void _showExportBackupDialog() {
final passController = TextEditingController();
showDialog(
context: context,
builder: (ctx) => AlertDialog(
backgroundColor: _cardColor,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(20),
side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
),
title: Row(
children: [
const Icon(Icons.cloud_upload_outlined, color: _accentColor),
const SizedBox(width: 10),
Expanded(
child: Text(
AppTranslations.tr('export_dialog_title'),
style: const TextStyle(
color: Colors.white,
fontSize: 18,
fontWeight: FontWeight.bold,
),
),
),
],
),
content: Column(
mainAxisSize: MainAxisSize.min,
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
AppTranslations.tr('export_dialog_desc'),
style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
),
const SizedBox(height: 14),
TextField(
controller: passController,
obscureText: true,
style: const TextStyle(color: Colors.white),
decoration: InputDecoration(
hintText: AppTranslations.tr('backup_pass_hint'),
hintStyle: TextStyle(color: Colors.grey.shade600),
filled: true,
fillColor: _bgColor,
enabledBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
borderSide:
BorderSide(color: Colors.white.withValues(alpha: 0.1)),
),
focusedBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
borderSide: const BorderSide(color: _accentColor),
),
),
),
],
),
actions: [
TextButton(
onPressed: () => Navigator.pop(ctx),
child: Text(
AppTranslations.tr('cancel'),
style: TextStyle(color: Colors.grey.shade400),
),
),
ElevatedButton(
style: ElevatedButton.styleFrom(
backgroundColor: _accentColor,
foregroundColor: Colors.black,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(10),
),
),
onPressed: () async {
final messenger = ScaffoldMessenger.of(context);
final dialogNav = Navigator.of(ctx);

if (passController.text.trim().length < 4) {
messenger.showSnackBar(
SnackBar(
content: Text(AppTranslations.tr('pass_min_4')),
behavior: SnackBarBehavior.floating,
),
);
return;
}
try {
final backupCode = await BackupService.createEncryptedBackup(
passController.text.trim());
await Clipboard.setData(ClipboardData(text: backupCode));
dialogNav.pop();
messenger.showSnackBar(
SnackBar(
content: Text(AppTranslations.tr('backup_copied_msg')),
backgroundColor: const Color(0xFF15803D),
behavior: SnackBarBehavior.floating,
duration: const Duration(seconds: 5),
),
);
} catch (e) {
messenger.showSnackBar(
SnackBar(
content: Text(AppTranslations.tr('export_error')),
backgroundColor: const Color(0xFFEF4444),
behavior: SnackBarBehavior.floating,
),
);
}
},
child: Text(
AppTranslations.tr('encrypt_copy'),
style: const TextStyle(fontWeight: FontWeight.bold),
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
backgroundColor: _cardColor,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(20),
side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
),
title: Row(
children: [
const Icon(Icons.restore_rounded, color: _accentColor),
const SizedBox(width: 10),
Expanded(
child: Text(
AppTranslations.tr('restore_dialog_title'),
style: const TextStyle(
color: Colors.white,
fontSize: 18,
fontWeight: FontWeight.bold,
),
),
),
],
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
hintStyle: TextStyle(color: Colors.grey.shade600),
filled: true,
fillColor: _bgColor,
enabledBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
borderSide:
BorderSide(color: Colors.white.withValues(alpha: 0.1)),
),
focusedBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
borderSide: const BorderSide(color: _accentColor),
),
),
),
const SizedBox(height: 12),
TextField(
controller: passController,
obscureText: true,
style: const TextStyle(color: Colors.white),
decoration: InputDecoration(
hintText: AppTranslations.tr('backup_pass_hint'),
hintStyle: TextStyle(color: Colors.grey.shade600),
filled: true,
fillColor: _bgColor,
enabledBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
borderSide:
BorderSide(color: Colors.white.withValues(alpha: 0.1)),
),
focusedBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
borderSide: const BorderSide(color: _accentColor),
),
),
),

],
),
actions: [
TextButton(
onPressed: () => Navigator.pop(ctx),
child: Text(
AppTranslations.tr('cancel'),
style: TextStyle(color: Colors.grey.shade400),
),
),
ElevatedButton(
style: ElevatedButton.styleFrom(
backgroundColor: _accentColor,
foregroundColor: Colors.black,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(10),
),
),
onPressed: () async {
final messenger = ScaffoldMessenger.of(context);
final dialogNav = Navigator.of(ctx);
try {
final count = await BackupService.restoreEncryptedBackup(
backupController.text,
passController.text.trim(),
);
dialogNav.pop();
final isAr = Hive.box('settings_box')
    .get('app_language', defaultValue: 'العربية') ==
'العربية';
messenger.showSnackBar(
SnackBar(
content: Text(isAr
? 'تم استرجاع $count ملاحظة بنجاح!'
    : 'Successfully restored $count notes!'),
backgroundColor: const Color(0xFF15803D),
behavior: SnackBarBehavior.floating,
),
);
} catch (e) {
messenger.showSnackBar(
SnackBar(
content: Text(AppTranslations.tr('restore_failed')),
backgroundColor: const Color(0xFFEF4444),
behavior: SnackBarBehavior.floating,
),
);
}
},
child: Text(
AppTranslations.tr('restore_now'),
style: const TextStyle(fontWeight: FontWeight.bold),
),
),
],
),
);
}
Widget _buildSectionTitle(String title) {
return Padding(
padding: const EdgeInsets.only(bottom: 8, left: 4, right: 4),
child: Text(
title,
style: TextStyle(
color: Colors.grey.shade400,
fontSize: 13,
fontWeight: FontWeight.w600,
letterSpacing: 0.4,
),
),
);
}
Widget _buildIconBadge(IconData icon, Color color) {
return Container(
padding: const EdgeInsets.all(10),
decoration: BoxDecoration(
color: color.withValues(alpha: 0.12),
borderRadius: BorderRadius.circular(12),
),
child: Icon(icon, color: color, size: 22),
);
}
Widget _buildSettingCard({
required IconData icon,
required Color iconColor,
required String title,
String? subtitle,
Widget? trailing,
VoidCallback? onTap,
}) {
return Material(
color: _cardColor,
borderRadius: BorderRadius.circular(16),
child: InkWell(
borderRadius: BorderRadius.circular(16),
onTap: onTap,
child: Container(
padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
decoration: BoxDecoration(
borderRadius: BorderRadius.circular(16),
border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
),
child: Row(
children: [
_buildIconBadge(icon, iconColor),
const SizedBox(width: 14),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
title,
style: const TextStyle(
color: Colors.white,
fontSize: 15,
fontWeight: FontWeight.w600,
),
),
if (subtitle != null) ...[
const SizedBox(height: 3),
Text(
subtitle,
style: TextStyle(
color: Colors.grey.shade400,
fontSize: 12,
),
),
],
],
),
),
if (trailing != null) trailing,
],
),
),
),
);
}
@override
Widget build(BuildContext context) {
return ValueListenableBuilder(
valueListenable: Hive.box('settings_box').listenable(),
builder: (context, Box settingsBox, _) {
final bool isBiometricEnabled =
settingsBox.get('biometric_enabled', defaultValue: false);
final String savedLang =
settingsBox.get('app_language', defaultValue: 'العربية');
final String selectedLanguage =
_supportedLanguages.contains(savedLang) ? savedLang : 'العربية';
final bool isAr = selectedLanguage == 'العربية';
return Scaffold(
backgroundColor: _bgColor,
appBar: AppBar(
backgroundColor: _bgColor,
surfaceTintColor: Colors.transparent,
elevation: 0,
iconTheme: const IconThemeData(color: _accentColor),
title: Text(
AppTranslations.tr('title'),
style: const TextStyle(
color: Colors.white,
fontSize: 18,
fontWeight: FontWeight.bold,
),
),
),
body: ScrollConfiguration(
behavior: ScrollConfiguration.of(context).copyWith(
dragDevices: {
PointerDeviceKind.touch,
PointerDeviceKind.mouse,
PointerDeviceKind.trackpad,
},
),
child: ListView(
padding: const EdgeInsets.fromLTRB(20, 8, 20, 60),
children: [
Center(
child: ConstrainedBox(
constraints: const BoxConstraints(maxWidth: 650),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
// 1. قسم إعدادات الرمز السري
_buildSectionTitle(AppTranslations.tr('pin_settings')),
_buildSettingCard(
icon: Icons.lock_outline_rounded,
iconColor: _accentColor,
title: AppTranslations.tr('change_real_pin'),
trailing: Icon(
Icons.arrow_forward_ios_rounded,
color: Colors.grey.shade500,
size: 16,
),
onTap: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (context) =>
const ChangePinScreen(isDecoyPin: false),
),
);
},
),
const SizedBox(height: 8),
_buildSettingCard(
icon: Icons.security_rounded,
iconColor: Colors.orangeAccent,
title: AppTranslations.tr('change_decoy_pin'),
trailing: Icon(
Icons.arrow_forward_ios_rounded,
color: Colors.grey.shade500,
size: 16,
),
onTap: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (context) =>
const ChangePinScreen(isDecoyPin: true),
),
);
},
),
const SizedBox(height: 16),
// 2. قسم البصمة
_buildSectionTitle(AppTranslations.tr('biometric')),
_buildSettingCard(
icon: Icons.fingerprint_rounded,
iconColor: _accentColor,
title: isAr
? 'فتح الخزنة بالبصمة أو الوجه'
    : 'Unlock with Fingerprint or Face',
trailing: Switch(
value: isBiometricEnabled,
activeThumbColor: _accentColor,
activeTrackColor:
_accentColor.withValues(alpha: 0.3),
onChanged: _toggleBiometric,
),
),
const SizedBox(height: 16),
// 3. قسم اللغة
_buildSectionTitle(AppTranslations.tr('app_language')),
_buildSettingCard(
icon: Icons.language_rounded,
iconColor: _accentColor,
title: selectedLanguage,
trailing: DropdownButtonHideUnderline(
child: DropdownButton(
value: selectedLanguage,
dropdownColor: _cardColor,
icon: const Icon(
Icons.keyboard_arrow_down_rounded,
color: _accentColor,
),
style: const TextStyle(
color: Colors.white,
fontSize: 14,
fontWeight: FontWeight.w500,
),
items: _supportedLanguages.map((String lang) {
return DropdownMenuItem(
value: lang,
child: Text(lang),
);
}).toList(),
onChanged: _changeLanguage,
),
),
),
const SizedBox(height: 16),
// 4. قسم النسخ الاحتياطي والاستعادة
_buildSectionTitle(
isAr
? 'النسخ الاحتياطي والاستعادة'
    : 'Backup & Restore',
),
_buildSettingCard(
icon: Icons.cloud_upload_outlined,
iconColor: _accentColor,
title: AppTranslations.tr('export_backup'),
subtitle: AppTranslations.tr('export_backup_sub'),
onTap: _showExportBackupDialog,
),
const SizedBox(height: 8),
_buildSettingCard(
icon: Icons.restore_rounded,
iconColor: Colors.tealAccent,
title: AppTranslations.tr('restore_backup'),
subtitle: AppTranslations.tr('restore_backup_sub'),
onTap: _showRestoreBackupDialog,
),
],
),
),
),
],
),
),
);
},
);
}
}

