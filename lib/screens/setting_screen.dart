import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:local_auth/local_auth.dart';
import 'change_pin_screen.dart';
import 'app_translations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final LocalAuthentication auth = LocalAuthentication();
  bool _isBiometricEnabled = false;
  String _selectedLanguage = 'العربية';

  final List<String> _supportedLanguages = ['العربية', 'English'];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    var settingsBox = Hive.box('settings_box');
    setState(() {
      _isBiometricEnabled = settingsBox.get('biometric_enabled', defaultValue: false);
      String saved = settingsBox.get('app_language', defaultValue: 'العربية');
      _selectedLanguage = _supportedLanguages.contains(saved) ? saved : 'العربية';
    });
  }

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
        setState(() {
          _isBiometricEnabled = value;
        });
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

  void _changeLanguage(String? newLang) async {
    if (newLang != null && newLang != _selectedLanguage) {
      var settingsBox = Hive.box('settings_box');
      await settingsBox.put('app_language', newLang);
      setState(() {
        _selectedLanguage = newLang;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppTranslations.tr('lang_changed')),
          backgroundColor: Colors.teal,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
            value: _isBiometricEnabled,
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
              child: DropdownButton<String>(
                isExpanded: true,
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