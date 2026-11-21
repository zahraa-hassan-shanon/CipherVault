import 'package:hive_flutter/hive_flutter.dart';

class AppTranslations {
  static String tr(String key) {
    var box = Hive.box('settings_box');
    String lang = box.get('app_language', defaultValue: 'العربية');

    const Map<String, Map<String, String>> dictionary = {
      'العربية': {
        // شاشة الإعدادات (SettingsScreen)
        'title': 'إعدادات الأمان والتطبيق',
        'pin_settings': 'إعدادات الرمز السري',
        'change_real_pin': 'تغيير الرمز الحقيقي',
        'change_decoy_pin': 'تغيير الرمز الوهمي (Decoy)',
        'biometric': 'المصادقة الحيوية',
        'enable_biometric': 'فتح التطبيق ببصمة الإصبع أو الوجه',
        'app_language': 'لغة التطبيق',
        'bio_enabled_msg': 'تم تفعيل بصمة الإصبع/الوجه بنجاح',
        'bio_disabled_msg': 'تم إلغاء تفعيل البصمة',
        'bio_not_supported': 'عذراً، جهازك لا يدعم المصادقة الحيوية',
        'bio_reason': 'يرجى تأكيد هويتك لتفعيل الدخول بالبصمة',
        'lang_changed': 'تم تغيير لغة التطبيق إلى العربية',

        // قسم النسخ الاحتياطي والاستعادة
        'backup_section': 'النسخ الاحتياطي والاستعادة',
        'export_backup': 'تصدير نسخة احتياطية مشفّرة',
        'export_backup_sub': 'تشفير الملاحظات ونسخها لحفظها خارج الهاتف',
        'restore_backup': 'استعادة من نسخة احتياطية',
        'restore_backup_sub': 'استرجاع ملاحظاتك بعد المسح أو تغيير الهاتف',
        'export_dialog_title': 'تصدير نسخة احتياطية مشفّرة',
        'export_dialog_desc': 'أدخل كلمة مرور لحماية النسخة. ستحتاجها لاسترجاع ملاحظاتك لاحقاً:',
        'backup_pass_hint': 'كلمة مرور النسخة الاحتياطية',
        'cancel': 'إلغاء',
        'encrypt_copy': 'تشفير ونسخ',
        'pass_min_4': 'اكتب كلمة مرور من 4 أحرف على الأقل',
        'backup_copied_msg': 'تم تشفير ونسخ النسخة الاحتياطية! احفظها في مكان آمن 🔒',
        'export_error': 'حدث خطأ أثناء التصدير',
        'restore_dialog_title': 'استعادة نسخة احتياطية',
        'paste_backup_hint': 'الصق كود النسخة الاحتياطية هنا (VAULT_BACKUP::...)',
        'restore_now': 'استرجاع الآن',
        'restore_failed': 'فشل الاسترجاع: تأكد من صحة الكود وكلمة المرور',

        // شاشة الملاحظات (NotesScreen)
        'vault_title': 'خزنة الملاحظات المشفرة',
        'search_notes': 'ابحث في الملاحظات...',
        'no_notes': 'لا توجد ملاحظات حتى الآن.\nاضغط على زر (+) لإضافة ملاحظة جديدة.',
        'no_search_results': 'لا توجد نتائج مطابقة لبحثك.',
        'secret_note': 'ملاحظة سرية',
        'untitled': 'بدون عنوان',
        'copy_secure_btn': 'نسخ آمن (يُمسح بعد 30 ثانية)',
        'copied_secure_msg': 'تم النسخ! سيتم مسح الحافظة تلقائياً بعد 30 ثانية 🔒',

        // شاشة إضافة ملاحظة (AddNoteScreen)
        'add_note_title': 'إضافة ملاحظة سرية جديدة',
        'note_title_label': 'عنوان الملاحظة',
        'note_content_label': 'محتوى الملاحظة السرية...',
        'save_encrypt_note': 'حفظ وتشفير الملاحظة',
        'empty_note_warning': 'الرجاء كتابة محتوى الملاحظة أولاً',
        'untitled_note': 'ملاحظة بدون عنوان',

        // شاشة تغيير الرمز (ChangePinScreen)
        'change_decoy_title': 'تغيير الرمز الوهمي',
        'old_pin_label': 'الرمز القديم',
        'new_pin_label': 'الرمز الجديد (4 أرقام)',
        'save_new_pin': 'حفظ الرمز الجديد',
        'wrong_old_pin': 'الرمز القديم غير صحيح!',
        'pin_length_warning': 'يجب أن يتكون الرمز الجديد من 4 أرقام!',
        'pin_changed_success': 'تم تغيير الرمز بنجاح! 🔒',

        // شاشة القفل (LockScreen)
        'scan_bio_vault': 'يرجى مسح البصمة أو الوجه لفتح الخزنة',
        'wrong_pin_attempts': 'رمز الـ PIN غير صحيح! المحاولات المتبقية:',
        'security_alert_title': 'تنبيه أمني خطير 🚨',
        'security_alert_body': 'تم تجاوز الحد الأقصى للمحاولات الخاطئة (3 مرات). حرصاً على أمان البيانات، تم مسح محتويات الخزنة.',
        'ok_btn': 'حسناً',
        'enter_security_pin': 'أدخل رمز الأمان للفتح',
        'remaining_attempts': 'المحاولات المتبقية:',
        'enter_pin_label': 'أدخل رمز الـ PIN',
        'confirm_pin_btn': 'تأكيد الرمز',
        'unlock_with_bio': 'الفتح بالبصمة أو الوجه',
      },
      'English': {
        // Settings Screen
        'title': 'Security & App Settings',
        'pin_settings': 'PIN Settings',
        'change_real_pin': 'Change Real PIN',
        'change_decoy_pin': 'Change Decoy PIN',
        'biometric': 'Biometric Authentication',
        'enable_biometric': 'Unlock with Fingerprint or Face',
        'app_language': 'App Language',
        'bio_enabled_msg': 'Biometric authentication enabled',
        'bio_disabled_msg': 'Biometric authentication disabled',
        'bio_not_supported': 'Sorry, your device does not support biometrics',
        'bio_reason': 'Please authenticate to enable biometric login',
        'lang_changed': 'App language changed to English',

        // Backup & Restore Section
        'backup_section': 'Backup & Restore',
        'export_backup': 'Export Encrypted Backup',
        'export_backup_sub': 'Encrypt and copy notes to save outside the device',
        'restore_backup': 'Restore from Backup',
        'restore_backup_sub': 'Recover your notes after wipe or device change',
        'export_dialog_title': 'Export Encrypted Backup',
        'export_dialog_desc': 'Enter a password to protect the backup. You will need it to restore later:',
        'backup_pass_hint': 'Backup Password',
        'cancel': 'Cancel',
        'encrypt_copy': 'Encrypt & Copy',
        'pass_min_4': 'Enter a password of at least 4 characters',
        'backup_copied_msg': 'Backup encrypted & copied! Save it in a safe place 🔒',
        'export_error': 'Error occurred while exporting',
        'restore_dialog_title': 'Restore Backup',
        'paste_backup_hint': 'Paste backup code here (VAULT_BACKUP::...)',
        'restore_now': 'Restore Now',
        'restore_failed': 'Restore failed: Check backup code and password',

        // Notes Screen
        'vault_title': 'Encrypted Notes Vault',
        'search_notes': 'Search notes...',
        'no_notes': 'No notes yet.\nTap the (+) button to add a new note.',
        'no_search_results': 'No matching results found.',
        'secret_note': 'Secret Note',
        'untitled': 'Untitled',
        'copy_secure_btn': 'Secure Copy (Clears in 30s)',
        'copied_secure_msg': 'Copied! Clipboard will clear automatically in 30s 🔒',

        // Add Note Screen
        'add_note_title': 'Add New Secret Note',
        'note_title_label': 'Note Title',
        'note_content_label': 'Secret note content...',
        'save_encrypt_note': 'Save & Encrypt Note',
        'empty_note_warning': 'Please write the note content first',
        'untitled_note': 'Untitled Note',

        // Change PIN Screen
        'change_decoy_title': 'Change Decoy PIN',
        'old_pin_label': 'Old PIN',
        'new_pin_label': 'New PIN (4 digits)',
        'save_new_pin': 'Save New PIN',
        'wrong_old_pin': 'Incorrect old PIN!',
        'pin_length_warning': 'New PIN must be 4 digits!',
        'pin_changed_success': 'PIN changed successfully! 🔒',

        // Lock Screen
        'scan_bio_vault': 'Please scan your fingerprint or face to unlock',
        'wrong_pin_attempts': 'Incorrect PIN! Remaining attempts:',
        'security_alert_title': 'Critical Security Alert 🚨',
        'security_alert_body': 'Maximum failed attempts (3 times) exceeded. For data security, the vault contents have been wiped.',
        'ok_btn': 'OK',
        'enter_security_pin': 'Enter Security PIN to Unlock',
        'remaining_attempts': 'Remaining attempts:',
        'enter_pin_label': 'Enter PIN',
        'confirm_pin_btn': 'Confirm PIN',
        'unlock_with_bio': 'Unlock with Fingerprint or Face',
      },
    };

    return dictionary[lang]?[key] ?? key;
  }
}