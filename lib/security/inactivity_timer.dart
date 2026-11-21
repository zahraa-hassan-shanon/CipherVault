import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InactivityTimer extends StatefulWidget {
  final Widget child;
  final int timeoutSeconds;
  final VoidCallback onTimeout;

  const InactivityTimer({
    super.key,
    required this.child,
    this.timeoutSeconds = 60,
    required this.onTimeout,
  });

  static VoidCallback? onExternalReset;

  static void reset() {
    _InactivityTimerState._activeInstance?._resetTimer();
    onExternalReset?.call();
  }

  @override
  State<InactivityTimer> createState() => _InactivityTimerState();
}

class _InactivityTimerState extends State<InactivityTimer> {
  static _InactivityTimerState? _activeInstance;
  Timer? _timer;

  void _resetTimer() {
    _timer?.cancel();
    InactivityTimer.onExternalReset?.call();
    _timer = Timer(Duration(seconds: widget.timeoutSeconds), () {
      if (mounted) {
        widget.onTimeout();
      }
    });
  }

  bool _onHardwareKey(KeyEvent event) {
    _resetTimer();
    return false;
  }

  @override
  void initState() {
    super.initState();
    _activeInstance = this;
    HardwareKeyboard.instance.addHandler(_onHardwareKey);
    _resetTimer();
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onHardwareKey);
    _timer?.cancel();
    if (_activeInstance == this) {
      _activeInstance = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (_) {
        _resetTimer();
        return false;
      },
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _resetTimer(),
        onPointerMove: (_) => _resetTimer(),
        onPointerSignal: (_) => _resetTimer(),
        child: widget.child,
      ),
    );
  }
}