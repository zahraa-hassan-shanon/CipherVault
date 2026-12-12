import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:local_auth/local_auth.dart';
import '../security/decoy_vault_service.dart';
import 'notes_screen.dart';
import 'app_translations.dart';

class LockScreen extends StatefulWidget {
const LockScreen({super.key});

@override
State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
final LocalAuthentication _localAuth = LocalAuthentication();

String _enteredPin = '';
final int _pinLength = 4;
int _failedAttempts = 0;
final int _maxAttempts = 3;
bool _isBiometricAvailable = false;
bool _isError = false;

// ألوان التصميم العصري
static const Color _bgColor = Color(0xFF0E1311);
static const Color _cardColor = Color(0xFF1A221F);
static const Color _accentColor = Color(0xFF4ADE80);
static const Color _errorColor = Color(0xFFEF4444);

@override
void initState() {
super.initState();
_checkAndTriggerBiometrics();
}

// التحقق من تفعيل البصمة في الإعدادات ودعم الجهاز لها
Future<void> _checkAndTriggerBiometrics() async {
final settingsBox = Hive.box('settings_box');
bool isBiometricEnabled =
settingsBox.get('biometric_enabled', defaultValue: true);

if (!isBiometricEnabled) {
setState(() => _isBiometricAvailable = false);
return;
}

try {
bool canCheck = await _localAuth.canCheckBiometrics;
bool isSupported = await _localAuth.isDeviceSupported();

if (canCheck && isSupported) {
if (mounted) {
setState(() => _isBiometricAvailable = true);
}
await _authenticateWithBiometrics();
}
} catch (_) {
if (mounted) {
setState(() => _isBiometricAvailable = false);
}
}
}

// فتح الخزنة الحقيقية عبر البصمة أو الوجه
Future<void> _authenticateWithBiometrics() async {
try {
bool authenticated = await _localAuth.authenticate(
localizedReason: AppTranslations.tr('scan_bio_vault'),
options: const AuthenticationOptions(
stickyAuth: true,
biometricOnly: true,
),
);

if (authenticated && mounted) {
_failedAttempts = 0;
Navigator.of(context).pushReplacement(
MaterialPageRoute(
builder: (context) => const NotesScreen(isDecoy: false)),
);
}
} catch (_) {}
}

void _onNumberTap(String digit) {
if (_enteredPin.length >= _pinLength) return;

HapticFeedback.lightImpact();
setState(() {
_isError = false;
_enteredPin += digit;
});

if (_enteredPin.length == _pinLength) {
_verifyPin();
}
}

void _onBackspace() {
if (_enteredPin.isEmpty) return;
HapticFeedback.selectionClick();
setState(() {
_isError = false;
_enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
});
}

void _handleFailedAttempt() {
HapticFeedback.heavyImpact();
setState(() {
_failedAttempts++;
_isError = true;
_enteredPin = '';
});

if (_failedAttempts >= _maxAttempts) {
_triggerEmergencyProtocol();
} else {
int remaining = _maxAttempts - _failedAttempts;
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content:
Text('${AppTranslations.tr('wrong_pin_attempts')} $remaining'),
backgroundColor: _errorColor,
behavior: SnackBarBehavior.floating,
),
);
}
}

void _triggerEmergencyProtocol() async {
try {
var box = Hive.box('secure_notes');
await box.clear();
} catch (_) {}
if (!mounted) return;
showDialog(
context: context,
barrierDismissible: false,
builder: (context) => AlertDialog(
backgroundColor: _cardColor,
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
title: Text(
AppTranslations.tr('security_alert_title'),
style: const TextStyle(color: _errorColor),
),
content: Text(
AppTranslations.tr('security_alert_body'),
style: const TextStyle(color: Colors.white70),
),
actions: [
TextButton(
onPressed: () {
Navigator.of(context).pop();
setState(() {
_failedAttempts = 0;
_isError = false;
_enteredPin = '';
});
},
child: Text(
AppTranslations.tr('ok_btn'),
style: const TextStyle(color: _accentColor),
),
),
],
),
);
}

Future<void> _verifyPin() async {
String enteredPin = _enteredPin.trim();
await Future.delayed(const Duration(milliseconds: 120));
VaultType result = await DecoyVaultService.verifyPin(enteredPin);

if (!mounted) return;

if (result == VaultType.real) {
_failedAttempts = 0;
Navigator.of(context).pushReplacement(
MaterialPageRoute(
builder: (context) => const NotesScreen(isDecoy: false)),
);
} else if (result == VaultType.decoy) {
_failedAttempts = 0;
Navigator.of(context).pushReplacement(
MaterialPageRoute(
builder: (context) => const NotesScreen(isDecoy: true)),
);
} else {
_handleFailedAttempt();
}
}

@override
Widget build(BuildContext context) {
final activeColor = _isError ? _errorColor : _accentColor;
final remaining = _maxAttempts - _failedAttempts;

return Scaffold(
backgroundColor: _bgColor,
body: SafeArea(
child: Center(
child: ConstrainedBox(
constraints: const BoxConstraints(maxWidth: 380),
child: Padding(
padding: const EdgeInsets.symmetric(horizontal: 24),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
const Spacer(flex: 2),

// أيقونة الدرع المتوهجة
Container(
width: 88,
height: 88,
decoration: BoxDecoration(
shape: BoxShape.circle,

  color: activeColor.withValues(alpha: 0.12),
boxShadow: [
BoxShadow(
color: activeColor.withValues(alpha:0.25),
blurRadius: 28,
spreadRadius: 2,
),
],
),
child: Icon(
Icons.shield_outlined,
size: 44,
color: activeColor,
),
),
const SizedBox(height: 24),

// العنوان
Text(
AppTranslations.tr('enter_security_pin'),
textAlign: TextAlign.center,
style: const TextStyle(
color: Colors.white,
fontSize: 19,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 6),

// عدد المحاولات المتبقية
Text(
'${AppTranslations.tr('remaining_attempts')} $remaining',
style: TextStyle(
color: _isError ? _errorColor : Colors.grey.shade400,
fontSize: 13,
),
),
const SizedBox(height: 28),

// دوائر إدخال الرمز السري (PIN Dots)
Directionality(
textDirection: TextDirection.ltr,
child: Row(
mainAxisAlignment: MainAxisAlignment.center,
children: List.generate(_pinLength, (index) {
final bool filled = index < _enteredPin.length;
return AnimatedContainer(
duration: const Duration(milliseconds: 180),
margin: const EdgeInsets.symmetric(horizontal: 10),
width: 15,
height: 15,
decoration: BoxDecoration(
shape: BoxShape.circle,
color: filled ? activeColor : Colors.transparent,
border: Border.all(
color:
filled ? activeColor : Colors.grey.shade600,
width: 1.8,
),
),
);
}),
),
),

const Spacer(flex: 1),

// لوحة الأرقام الدائرية
_buildKeypad(activeColor),

const Spacer(flex: 2),
],
),
),
),
),
),
);
}

Widget _buildKeypad(Color accentColor) {
const buttons = [
'1', '2', '3',
'4', '5', '6',
'7', '8', '9',
'bio', '0', 'del',
];

return Directionality(
textDirection: TextDirection.ltr,
child: GridView.builder(
shrinkWrap: true,
physics: const NeverScrollableScrollPhysics(),
padding: const EdgeInsets.symmetric(horizontal: 20),
gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
crossAxisCount: 3,
mainAxisSpacing: 16,
crossAxisSpacing: 22,
childAspectRatio: 1,
),
itemCount: buttons.length,
itemBuilder: (context, index) {
final item = buttons[index];

if (item == 'bio') {
if (!_isBiometricAvailable) return const SizedBox.shrink();

return InkWell(
customBorder: const CircleBorder(),
onTap: _authenticateWithBiometrics,
child: Center(
child: Icon(Icons.fingerprint, size: 32, color: accentColor),
),
);
}
if (item == 'del') {
return InkWell(
customBorder: const CircleBorder(),
onTap: _onBackspace,
child: Center(
child: Icon(
Icons.backspace_outlined,
size: 24,
color: Colors.grey.shade400,
),
),
);
}
return Material(
color: _cardColor,
shape: CircleBorder(

  side: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
),
child: InkWell(
customBorder: const CircleBorder(),
onTap: () => _onNumberTap(item),
child: Center(
child: Text(
item,
style: const TextStyle(
fontSize: 24,
fontWeight: FontWeight.w500,
color: Colors.white,
),
),
),
),
);
},
),
);
}
}

