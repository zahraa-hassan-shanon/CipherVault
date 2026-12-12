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
  bool _isSaving = false;

  // ألوان التصميم الموحدة مع باقي التطبيق
  static const Color _bgColor = Color(0xFF0E1311);
  static const Color _cardColor = Color(0xFF1A221F);
  static const Color _accentColor = Color(0xFF4ADE80);

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    if (_isSaving) return;

    if (_contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppTranslations.tr('empty_note_warning')),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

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
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _accentColor),
        title: Row(
          children: [
            Flexible(
              child: Text(
                AppTranslations.tr('add_note_title'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _cardColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: _accentColor.withValues(alpha: 0.25),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock, size: 11, color: _accentColor),
                  SizedBox(width: 4),
                  Text(
                    'AES-256',
                    style: TextStyle(
                      color: _accentColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveNote,
              icon: _isSaving
                  ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.black,
                ),
              )
                  : const Icon(Icons.check_rounded, size: 18, color: Colors.black),
              label: Text(
                AppTranslations.tr('save_encrypt_note'),
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentColor,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 750),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // بطاقة المحرر المتكاملة
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.06),
                      ),
                    ),
                    child: Column(
                      children: [
                        // حقل العنوان بخط عريض وبدون حدود مزعجة
                        TextField(
                          controller: _titleController,
                          onChanged: (_) => InactivityTimer.reset(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: InputDecoration(
                            hintText: AppTranslations.tr('note_title_label'),
                            hintStyle: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 21,
                              fontWeight: FontWeight.w600,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        Divider(
                          color: Colors.white.withValues(alpha: 0.08),
                          height: 24,
                        ),
                        // مساحة كتابة المحتوى
                        Expanded(
                          child: TextField(
                            controller: _contentController,
                            onChanged: (_) => InactivityTimer.reset(),
                            maxLines: null,
                            expands: true,
                            textAlignVertical: TextAlignVertical.top,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              height: 1.6,
                            ),
                            decoration: InputDecoration(
                              hintText: AppTranslations.tr('note_content_label'),
                              hintStyle: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 15,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // شريط التشفير السفلي
                Center(
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: _cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _accentColor.withValues(alpha: 0.15),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          size: 14,
                          color: _accentColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'End-to-End Local Encryption Active',
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}