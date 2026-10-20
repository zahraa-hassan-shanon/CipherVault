import 'dart:convert';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CryptoHelper {
  static final _secureStorage = const FlutterSecureStorage();
  static const String _keyStorageKey = 'aes_encryption_key_v1';

  /// توليد أو استرجاع مفتاح تشفير آمن بطول 256-bit من التخزين الآمن
  static Future<encrypt.Key> _getOrCreateKey() async {
    String? storedKey = await _secureStorage.read(key: _keyStorageKey);

    if (storedKey == null) {
      final key = encrypt.Key.fromSecureRandom(32); // مفتاح 256-bit
      await _secureStorage.write(key: _keyStorageKey, value: base64Encode(key.bytes));
      return key;
    }

    return encrypt.Key(base64Decode(storedKey));
  }

  /// جلب مفتاح التشفير بصيغة Uint8List المخصصة لقاعدة بيانات Hive
  static Future<Uint8List> getEncryptionKey() async {
    final encKey = await _getOrCreateKey();
    return encKey.bytes;
  }

  /// دالة لتشفير نصوص الملاحظات
  static Future<String> encryptText(encrypt.Encrypter? encrypter, String plainText) async {
    final key = await _getOrCreateKey();
    final iv = encrypt.IV.fromSecureRandom(16); // متجه تهيئة عشوائي لكل عملية تشفير
    final localEncrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.gcm));

    final encrypted = localEncrypter.encrypt(plainText, iv: iv);

    // دمج المتجه مع النص المشفر لحفظهما معا
    return base64Encode(iv.bytes + encrypted.bytes);
  }

  /// دالة لفك تشفير نصوص الملاحظات
  static Future<String> decryptText(String encryptedText) async {
    final key = await _getOrCreateKey();
    final decodedBytes = base64Decode(encryptedText);

    final iv = encrypt.IV(decodedBytes.sublist(0, 16));
    final cipherBytes = decodedBytes.sublist(16);

    final localEncrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.gcm));

    return localEncrypter.decrypt(encrypt.Encrypted(cipherBytes), iv: iv);
  }
}
