import 'package:hive_flutter/hive_flutter.dart';
import '../security/crypto_helper.dart';

class DatabaseService {
  static const String notesBoxName = 'secure_notes_box';

  /// تهيئة قاعدة بيانات Hive وفتح الصندوق مع التشفير
  static Future<Box> openEncryptedBox() async {
    await Hive.initFlutter();

    if (Hive.isBoxOpen(notesBoxName)) {
      return Hive.box(notesBoxName);
    }

    // جلب مفتاح التشفير الآمن
    final encryptionKey = await CryptoHelper.getEncryptionKey();

    return await Hive.openBox(
      notesBoxName,
      encryptionCipher: HiveAesCipher(encryptionKey),
    );
  }

  /// حفظ ملاحظة مشفرة جديدة
  static Future<void> saveNote(String id, String title, String content) async {
    var box = await openEncryptedBox();

    await box.put(id, {
      'id': id,
      'title': title,
      'content': content,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  /// استرجاع كافة الملاحظات
  static Future<List<Map<dynamic, dynamic>>> getAllNotes() async {
    var box = await openEncryptedBox();
    return box.values.cast<Map<dynamic, dynamic>>().toList();
  }

  /// حذف ملاحظة
  static Future<void> deleteNote(String id) async {
    var box = await openEncryptedBox();
    await box.delete(id);
  }
}