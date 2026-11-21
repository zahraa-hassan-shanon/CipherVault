import 'dart:async';
import 'package:flutter/services.dart';

class ClipboardService {
  static const _channel = MethodChannel('com.example.secure_notes/clipboard');
  static Timer? _clearTimer;
  static bool _hasSensitiveData = false;

  static Future<void> copyAndSecure(String text, {int clearAfterSeconds = 30}) async {
    _clearTimer?.cancel();

    await Clipboard.setData(ClipboardData(text: text));
    _hasSensitiveData = true;

    try {
      await _channel.invokeMethod('scheduleClear', {'seconds': clearAfterSeconds});
    } catch (_) {}

    _clearTimer = Timer(Duration(seconds: clearAfterSeconds), () async {
      await clearNow();
    });
  }

  static Future<void> clearNow() async {
    _clearTimer?.cancel();
    if (_hasSensitiveData) {
      try {
        await _channel.invokeMethod('clearNow');
      } catch (_) {}
      await Clipboard.setData(const ClipboardData(text: ' '));
      await Clipboard.setData(const ClipboardData(text: ''));
      _hasSensitiveData = false;
    }
  }
}