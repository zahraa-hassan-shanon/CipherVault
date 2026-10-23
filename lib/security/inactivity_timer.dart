import 'dart:async';
import 'package:flutter/material.dart';

class InactivityTimer extends StatefulWidget {
  final Widget child;
  final int timeoutSeconds; // مدة الخمول بالثواني (مثلاً 60 ثانية)
  final VoidCallback onTimeout; // الدالة التي ستعمل عند انتهاء الوقت (قفل التطبيق)

  const InactivityTimer({
    Key? key,
    required this.child,
    this.timeoutSeconds = 60,
    required this.onTimeout,
  }) : super(key: key);

  @override
  _InactivityTimerState createState() => _InactivityTimerState();
}

class _InactivityTimerState extends State<InactivityTimer> {
  Timer? _timer;

  // إعادة ضبط المؤقت عند أي تفاعل للمستخدم
  void _resetTimer() {
    _timer?.cancel();
    _timer = Timer(Duration(seconds: widget.timeoutSeconds), () {
      widget.onTimeout();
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
    // نستخدم Listener لمراقبة لمسات وحركات المستخدم في الشاشة بالكامل
    return Listener(
      onPointerDown: (_) => _resetTimer(),
      onPointerMove: (_) => _resetTimer(),
      child: widget.child,
    );
  }
}
