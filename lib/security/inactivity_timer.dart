import 'dart:async';
import 'package:flutter/material.dart';

class InactivityTimer extends StatefulWidget {
  final Widget child;
  final int timeoutSeconds; // مدة الخمول بالثواني (مثلاً 60 ثانية)
  final VoidCallback onTimeout; // الدالة التي ستعمل عند انتهاء الوقت (قفل التطبيق)

  const InactivityTimer({
    super.key,
    required this.child,
    this.timeoutSeconds = 10,
    required this.onTimeout,
  });

  @override
  State<InactivityTimer> createState() => _InactivityTimerState();
}

class _InactivityTimerState extends State<InactivityTimer> {
  Timer? _timer;

  // إعادة ضبط المؤقت عند أي تفاعل حقيقي للمستخدم
  void _resetTimer() {
    _timer?.cancel();
    _timer = Timer(Duration(seconds: widget.timeoutSeconds), () {
      // التأكد من أن الـ Widget لا يزال موجوداً في الشجرة قبل تنفيذ الحدث
      if (mounted) {
        widget.onTimeout();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _resetTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // نستخدم Listener لمراقبة النقر أو اللمس أو إشارات الإدخال دون إهدار للأداء
    return Listener(
      onPointerDown: (_) => _resetTimer(), // عند النقر أو اللمس
      onPointerSignal: (_) => _resetTimer(), // عند حركة عجلة الماوس أو الإشارات
      child: widget.child,
    );
  }
}