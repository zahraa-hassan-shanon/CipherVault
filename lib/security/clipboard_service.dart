import 'dart:async';
import 'package:flutter/services.dart';

class ClipboardService {
  // نسخ النص ومسحه تلقائياً بعد 30 ثانية حمايةً للبيانات
  static Future<void> copyAndSecure(String text, {int clearAfterSeconds = 30}) async {
    await Clipboard.setData(ClipboardData(text: text));

    // مؤقت لمسح الحافظة بعد انقضاء الوقت المحدد
    Timer(Duration(seconds: clearAfterSeconds), () async {
      ClipboardData? currentData = await Clipboard.getData(Clipboard.kTextPlain);
      // مسح الحافظة فقط إذا كان النص المنسوخ هو نفس النص الحساس
      if (currentData?.text == text) {
        await Clipboard.setData(const ClipboardData(text: ''));
      }
    });
  }
}