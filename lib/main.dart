import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'security/crypto_helper.dart';
import 'screens/lock_screen.dart';
import 'security/inactivity_timer.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // جلب مفتاح التشفير الآمن وفتح صندوق الملاحظات مشفراً بالكامل (AES-256)
  final encryptionKey = await CryptoHelper.getEncryptionKey();

  // 1. صندوق الملاحظات الأصلي
  await Hive.openBox(
    'secure_notes',
    encryptionCipher: HiveAesCipher(encryptionKey),
  );

  // 2. صندوق الملاحظات الوهمي (تأكد أن الاسم هنا يطابق الاسم في باقي ملفات التطبيق)
  await Hive.openBox(
    'decoy_notes',
    encryptionCipher: HiveAesCipher(encryptionKey),
  );

  // 3. صندوق الإعدادات
  await Hive.openBox('settings_box');

  runApp(const SecureNotesApp());
}

class SecureNotesApp extends StatefulWidget {
  const SecureNotesApp({super.key});

  @override
  State<SecureNotesApp> createState() => _SecureNotesAppState();
}

class _SecureNotesAppState extends State<SecureNotesApp> with WidgetsBindingObserver {
  bool _isPrivacyShieldVisible = false;
  Timer? _inactivityTimer;
  final int _timeoutSeconds = 60; // القفل التلقائي بعد 60 ثانية خمول

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    InactivityTimer.onExternalReset = _resetInactivityTimer;
    _resetInactivityTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _inactivityTimer?.cancel();
    super.dispose();
  }

  void _resetInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(Duration(seconds: _timeoutSeconds), _lockApp);
  }

  void _lockApp() {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LockScreen()),
          (route) => false,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      setState(() => _isPrivacyShieldVisible = true);
    }

    if (state == AppLifecycleState.paused) {
      _inactivityTimer?.cancel();
      _lockApp();
    }

    if (state == AppLifecycleState.resumed) {
      setState(() => _isPrivacyShieldVisible = false);
      _resetInactivityTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box('settings_box').listenable(keys: ['app_language']),
      builder: (context, Box box, _) {
        String savedLang = box.get('app_language', defaultValue: 'العربية');
        Locale currentLocale = savedLang == 'English' ? const Locale('en') : const Locale('ar');

        return MaterialApp(
          navigatorKey: navigatorKey,
          title: 'SecureNotes Vault Pro',
          debugShowCheckedModeBanner: false,
          locale: currentLocale,
          supportedLocales: const [
            Locale('ar'),
            Locale('en'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            primarySwatch: Colors.deepPurple,
            useMaterial3: true,
          ),
          builder: (context, child) {
            return Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) => _resetInactivityTimer(),
              onPointerMove: (_) => _resetInactivityTimer(),
              child: Stack(
                children: [
                  if (child != null) child,
                  if (_isPrivacyShieldVisible)
                    Container(
                      color: const Color(0xFF121212),
                      child: const Center(
                        child: Icon(
                          Icons.lock_outline,
                          size: 85,
                          color: Colors.tealAccent,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
          home: const LockScreen(),
        );
      },
    );
  }
}