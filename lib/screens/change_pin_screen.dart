import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app_translations.dart';

class ChangePinScreen extends StatefulWidget {
  final bool isDecoyPin; // تحديد ما إذا كنا نغير الرمز الوهمي أم الحقيقي
  const ChangePinScreen({super.key, required this.isDecoyPin});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  final TextEditingController _oldPinController = TextEditingController();
  final TextEditingController _newPinController = TextEditingController();

  @override
  void dispose() {
    _oldPinController.dispose();
    _newPinController.dispose();
    super.dispose();
  }

  void _saveNewPin() async {
    var settingsBox = Hive.box('settings_box');
    String oldPinEntered = _oldPinController.text.trim();
    String newPinEntered = _newPinController.text.trim();

    // تحديد المفتاح والقيمة الافتراضية حسب نوع الرمز
    String pinKey = widget.isDecoyPin ? 'decoy_pin' : 'real_pin';
    String defaultPin = widget.isDecoyPin ? '0000' : '1234';
    String currentStoredPin = settingsBox.get(pinKey, defaultValue: defaultPin);

    // التحقق من صحة الرمز القديم
    if (oldPinEntered != currentStoredPin) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppTranslations.tr('wrong_old_pin')),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // التحقق من أن الرمز الجديد يتكون من 4 أرقام
    if (newPinEntered.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppTranslations.tr('pin_length_warning')),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // حفظ الرمز الجديد في Hive
    await settingsBox.put(pinKey, newPinEntered);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppTranslations.tr('pin_changed_success')),
        backgroundColor: Colors.teal,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: Text(
          widget.isDecoyPin
              ? AppTranslations.tr('change_decoy_title')
              : AppTranslations.tr('change_real_pin'),
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E1E1E),
        iconTheme: const IconThemeData(color: Colors.tealAccent),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(
              controller: _oldPinController,
              obscureText: true,
              maxLength: 4,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: AppTranslations.tr('old_pin_label'),
                labelStyle: const TextStyle(color: Colors.grey),
                counterText: '',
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
            const SizedBox(height: 20),
            TextField(
              controller: _newPinController,
              obscureText: true,
              maxLength: 4,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: AppTranslations.tr('new_pin_label'),
                labelStyle: const TextStyle(color: Colors.grey),
                counterText: '',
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
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveNewPin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.tealAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  AppTranslations.tr('save_new_pin'),
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}