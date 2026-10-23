import 'package:flutter/widgets.dart';

class SecurityLifecycleObserver with WidgetsBindingObserver {
  // دالة يتم استدعاؤها عندما ينتقل التطبيق للخلفية ويجب قفله
  final VoidCallback onLockRequired;

  SecurityLifecycleObserver({required this.onLockRequired});

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // إذا انتقل التطبيق إلى الخلفية (Paused) أو أصبح غير نشط (Inactive)
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      onLockRequired();
    }
  }
}