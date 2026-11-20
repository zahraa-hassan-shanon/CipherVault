import 'package:flutter/material.dart';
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
  final TextEditingController _pinController = TextEditingController();
  final LocalAuthentication _localAuth = LocalAuthentication();

  int _failedAttempts = 0;
  final int _maxAttempts = 3;
  bool _isBiometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _checkAndTriggerBiometrics();
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  // التحقق من تفعيل البصمة في الإعدادات ودعم الجهاز لها
  Future<void> _checkAndTriggerBiometrics() async {
    final settingsBox = Hive.box('settings_box');
    // يقرأ حالة تفعيل البصمة من الإعدادات (يفترض أنها مفعلة افتراضياً)
    bool isBiometricEnabled = settingsBox.get('biometric_enabled', defaultValue: true);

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
          MaterialPageRoute(builder: (context) => const NotesScreen(isDecoy: false)),
        );
      }
    } catch (_) {}
  }

  void _handleFailedAttempt() {
    setState(() {
      _failedAttempts++;
    });

    if (_failedAttempts >= _maxAttempts) {
      _triggerEmergencyProtocol();
    } else {
      int remaining = _maxAttempts - _failedAttempts;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppTranslations.tr('wrong_pin_attempts')} $remaining'),
          backgroundColor: Colors.redAccent,
        ),
      );
      _pinController.clear();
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
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text(
          AppTranslations.tr('security_alert_title'),
          style: const TextStyle(color: Colors.redAccent),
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
                _pinController.clear();
              });
            },
            child: Text(
              AppTranslations.tr('ok_btn'),
              style: const TextStyle(color: Colors.tealAccent),
            ),
          ),
        ],
      ),
    );
  }

  void _verifyPin() async {
    String enteredPin = _pinController.text.trim();
    VaultType result = await DecoyVaultService.verifyPin(enteredPin);

    if (!mounted) return;

    if (result == VaultType.real) {
      _failedAttempts = 0;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const NotesScreen(isDecoy: false)),
      );
    } else if (result == VaultType.decoy) {
      _failedAttempts = 0;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const NotesScreen(isDecoy: true)),
      );
    } else {
      _handleFailedAttempt();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Center(
        child: SingleChildScrollView(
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
              Text(
                AppTranslations.tr('enter_security_pin'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${AppTranslations.tr('remaining_attempts')} ${_maxAttempts - _failedAttempts}',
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
                  onSubmitted: (_) => _verifyPin(),
                  style: const TextStyle(
                    color: Colors.white,
                    letterSpacing: 8,
                    fontSize: 18,
                  ),
                  decoration: InputDecoration(
                    labelText: AppTranslations.tr('enter_pin_label'),
                    labelStyle: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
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
                child: Text(
                  AppTranslations.tr('confirm_pin_btn'),
                  style: const TextStyle(color: Colors.tealAccent, fontSize: 16),
                ),
              ),

              // زر البصمة والوجه (يظهر عند دعم الجهاز وتفعيله)
              if (_isBiometricAvailable) ...[
                const SizedBox(height: 30),
                InkWell(
                  onTap: _authenticateWithBiometrics,
                  borderRadius: BorderRadius.circular(50),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.tealAccent, width: 1.5),
                      color: const Color(0xFF1E1E1E),
                    ),
                    child: const Icon(
                      Icons.fingerprint,
                      size: 46,
                      color: Colors.tealAccent,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  AppTranslations.tr('unlock_with_bio'),
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}