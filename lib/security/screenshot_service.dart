import 'dart:io' show Platform;
import 'package:flutter/widgets.dart';
import 'package:flutter_windowmanager_plus/flutter_windowmanager_plus.dart';

class ScreenshotService {
  /// تفعيل الحماية لمنع لقطات الشاشة وتسجيل الشاشة (يعمل على نظام أندرويد)
  static Future<void> enableSecureMode() async {
    if (Platform.isAndroid) {
      try {
        await FlutterWindowManagerPlus.addFlags(FlutterWindowManagerPlus.FLAG_SECURE);
      } catch (e) {
        // في حال حدوث أي استثناء أثناء تطبيق الحماية
        debugPrint('فشل تفعيل حماية لقطات الشاشة: $e');
      }
    }
    // ملاحظة: أنظمة iOS تحبذ تطبيق هذه الميزة عبر Native Code أو حزم مخصصة أخرى عند الحاجة.
  }

  /// إلغاء الحماية (إذا احتجتِ لذلك في حالات معينة)
  static Future<void> disableSecureMode() async {
    if (Platform.isAndroid) {
      try {
        await FlutterWindowManagerPlus.clearFlags(FlutterWindowManagerPlus.FLAG_SECURE);
      } catch (e) {
        debugPrint('فشل إلغاء حماية لقطات الشاشة: $e');
      }
    }
  }
}