import 'dart:convert';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:hive_flutter/hive_flutter.dart';
import 'crypto_helper.dart';

class BackupService {
  // اشتقاق مفتاح تشفير 256-bit من كلمة مرور النسخة الاحتياطية
  static encrypt.Key _deriveKeyFromPassword(String password) {
    final bytes = utf8.encode(password);
    final keyBytes = Uint8List(32);
    for (int i = 0; i < 32; i++) {
      // خلط البايتات مع إزاحة لضمان مفتاح بطول 32 بايت
      keyBytes[i] = (bytes[i % bytes.length] ^ ((i * 31 + bytes.length) & 0xFF));
    }
    return encrypt.Key(keyBytes);
  }

  /// 1. تصدير جميع الملاحظات كـ نص مشفر محمي بكلمة مرور يختارها المستخدم
  static Future<String> createEncryptedBackup(String backupPassword) async {
    final notesBox = Hive.box('secure_notes');
    List<Map<String, dynamic>> plainNotes = [];

    for (int i = 0; i < notesBox.length; i++) {
      final item = notesBox.getAt(i);
      if (item is Map) {
        try {
          // فك تشفير الملاحظة بمفتاح الهاتف الحالي قبل إعادة تشفيرها بكلمة مرور النسخة
          final title = await CryptoHelper.decryptText(item['title'] ?? '');
          final content = await CryptoHelper.decryptText(item['content'] ?? '');
          plainNotes.add({
            'title': title,
            'content': content,
            'date': item['date'] ?? DateTime.now().toString(),
          });
        } catch (_) {
          // تجاهل أي سجل تالف
        }
      }
    }

    final jsonPayload = jsonEncode({
      'app': 'SecureNotesVault',
      'version': 1,
      'notes': plainNotes,
    });

    final key = _deriveKeyFromPassword(backupPassword);
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.gcm));
    final encrypted = encrypter.encrypt(jsonPayload, iv: iv);

    // صيغة مميزة للنسخة الاحتياطية لسهولة التحقق منها
    return 'VAULT_BACKUP::${base64Encode(iv.bytes + encrypted.bytes)}';
  }

  /// 2. استعادة الملاحظات من النص المشفر وإعادة تشفيرها بمفتاح الهاتف الجديد
  static Future<int> restoreEncryptedBackup(String backupString, String backupPassword) async {
    final cleaned = backupString.trim();
    if (!cleaned.startsWith('VAULT_BACKUP::')) {
      throw Exception('صيغة النسخة الاحتياطية غير صحيحة');
    }

    final rawBase64 = cleaned.replaceFirst('VAULT_BACKUP::', '');
    final decodedBytes = base64Decode(rawBase64);

    if (decodedBytes.length <= 16) {
      throw Exception('بيانات النسخة تالفة');
    }

    final iv = encrypt.IV(decodedBytes.sublist(0, 16));
    final cipherBytes = decodedBytes.sublist(16);

    final key = _deriveKeyFromPassword(backupPassword);
    final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.gcm));

    // فك التشفير (سيرمي خطأ تلقائياً إذا كانت كلمة المرور خاطئة)
    final decryptedJson = encrypter.decrypt(encrypt.Encrypted(cipherBytes), iv: iv);
    final Map<String, dynamic> data = jsonDecode(decryptedJson);

    if (data['app'] != 'SecureNotesVault' || data['notes'] == null) {
      throw Exception('محتوى النسخة غير صالح');
    }

    final List<dynamic> notesList = data['notes'];
    final notesBox = Hive.box('secure_notes');
    int restoredCount = 0;

    for (var note in notesList) {
      final encryptedTitle = await CryptoHelper.encryptText(null, note['title'].toString());
      final encryptedContent = await CryptoHelper.encryptText(null, note['content'].toString());

      await notesBox.add({
        'title': encryptedTitle,
        'content': encryptedContent,
        'date': note['date'] ?? DateTime.now().toString(),
      });
      restoredCount++;
    }

    return restoredCount;
  }
}