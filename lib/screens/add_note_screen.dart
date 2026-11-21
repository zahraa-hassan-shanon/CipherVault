import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../security/crypto_helper.dart';
import 'app_translations.dart';
import '../security/inactivity_timer.dart';

class AddNoteScreen extends StatefulWidget {
  final bool isDecoy;
  const AddNoteScreen({super.key, this.isDecoy = false});

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveNote() async {
    if (_contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppTranslations.tr('empty_note_warning')),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final boxName = widget.isDecoy ? 'decoy_notes' : 'secure_notes';
    final box = Hive.box(boxName);

    String rawTitle = _titleController.text.trim().isEmpty
        ? AppTranslations.tr('untitled_note')
        : _titleController.text.trim();
    String rawContent = _contentController.text.trim();

    // تشفير العنوان والمحتوى باستخدام AES-256-GCM عبر CryptoHelper
    String encryptedTitle = await CryptoHelper.encryptText(null, rawTitle);
    String encryptedContent = await CryptoHelper.encryptText(null, rawContent);

    await box.add({
      'title': encryptedTitle,
      'content': encryptedContent,
      'date': DateTime.now().toString(),
    });

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: Text(
          AppTranslations.tr('add_note_title'),
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF1E1E1E),
        iconTheme: const IconThemeData(color: Colors.tealAccent),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              onChanged: (_) => InactivityTimer.reset(), // تحديث المؤقت عند كتابة العنوان
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                labelText: AppTranslations.tr('note_title_label'),
                labelStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.title, color: Colors.tealAccent),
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
            const SizedBox(height: 20),
            Expanded(
              child: TextField(
                controller: _contentController,
                onChanged: (_) => InactivityTimer.reset(), // تحديث المؤقت عند كتابة المحتوى
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: InputDecoration(
                  labelText: AppTranslations.tr('note_content_label'),
                  labelStyle: const TextStyle(color: Colors.grey),
                  alignLabelWithHint: true,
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
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _saveNote,
                icon: const Icon(Icons.lock_rounded, color: Colors.white),
                label: Text(
                  AppTranslations.tr('save_encrypt_note'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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