# CipherVault

![Flutter](https://shields.io)
![Dart](https://shields.io)
![Encryption](https://shields.io)
![Platform](https://shields.io)

**CipherVault** is an offline-first encrypted notes application built with Flutter. It is designed to protect sensitive text records using local AES-256-GCM encryption, biometric authentication, and plausible deniability mechanisms.

---

## Core Security Architecture

- **AES-256-GCM Encryption:** All note titles and bodies are encrypted locally prior to persistence in Hive boxes.
- **Plausible Deniability (Decoy Vault):** Dual-PIN authentication architecture. The primary PIN unlocks `secure_notes`, while a secondary duress PIN unlocks an isolated `decoy_notes` box without revealing the existence of the primary vault.
- **Biometric Authentication:** Hardware-backed fingerprint and facial recognition support via `local_auth`.
- **Intruder Wipe Protocol:** Automatically purges the primary encrypted Hive box after 3 consecutive failed PIN attempts.
- **Encrypted Backup & Restore:** Exports vault contents into a password-derived encrypted payload for portable recovery.
- **Session & Clipboard Hygiene:** Auto-locks the application on user inactivity and clears copied sensitive strings from the system clipboard.
- **Localization:** Full support for Arabic (RTL) and English (LTR).

---

## Project Structure

```text
lib/
├── main.dart
├── screens/
│   ├── lock_screen.dart         # PIN keypad & biometric prompt
│   ├── notes_screen.dart        # Encrypted vault grid & search
│   ├── add_note_screen.dart     # Note creation & encryption trigger
│   ├── setting_screen.dart      # Security, backup & localization settings
│   ├── change_pin_screen.dart   # Primary & decoy PIN configuration
│   └── app_translations.dart    # Localization dictionary (AR/EN)
└── security/
    ├── crypto_helper.dart       # AES-256-GCM encryption/decryption routines
    ├── decoy_vault_service.dart # Dual-PIN verification logic
    ├── backup_service.dart      # Encrypted export/import serialization
    ├── clipboard_service.dart   # Timed clipboard clearing
    └── inactivity_timer.dart    # Idle session lock handler
```

---

## Setup & Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com
   cd CipherVault
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the application:**
   ```bash
   flutter run
   ```

---

## نظرة عامة (العربية)

**CipherVault** هو تطبيق لإدارة وحماية الملاحظات الحساسة يعمل دون اتصال بالإنترنت، مطوّر باستخدام إطار العمل **Flutter** مع التركيز على تطبيق مفاهيم أمن المعلومات عملياً:

- **تشفير محلي (AES-256-GCM):** تشفير العناوين والمحتوى محلياً قبل تخزينها في قواعد بيانات Hive.
- **الخزنة الوهمية (Decoy Vault):** نظام تحقق مزدوج يتيح تعيين رمز سري أساسي للخزنة الحقيقية، ورمز ثانوي يفتح خزنة وهمية منفصلة تماماً عند الحاجة.
- **المصادقة البيومترية:** دعم فتح الخزنة عبر بصمة الإصبع أو التعرف على الوجه.
- **بروتوكول الحماية من المتطفلين:** مسح محتويات الخزنة الحقيقية تلقائياً عند إدخال الرمز السري بشكل خاطئ 3 مرات متتالية.
- **النسخ الاحتياطي المشفّر:** تصدير واستعادة الملاحظات عبر نص مشفّر محمي بكلمة مرور.
-