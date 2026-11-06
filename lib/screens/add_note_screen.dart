import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AddNoteScreen extends StatefulWidget {
  const AddNoteScreen({super.key});

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
final TextEditingController _titleController = TextEditingController();
final TextEditingController _contentController = TextEditingController();

// دالة حفظ الملاحظة في صندوق Hive
void _saveNote() async {
if (_contentController.text.trim().isEmpty) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('الرجاء كتابة محتوى الملاحظة أولاً'),
backgroundColor: Colors.redAccent,
),
);
return;
}

final box = Hive.box('secure_notes');

// تخزين الملاحظة على شكل خريطة Map تحتوي على العنوان والمحتوى
await box.add({
'title': _titleController.text.trim().isEmpty
? 'ملاحظة بدون عنوان'
: _titleController.text.trim(),
'content': _contentController.text.trim(),
'date': DateTime.now().toString(),
});

if (!mounted) return;
Navigator.pop(context); // العودة للشاشة الرئيسية بعد الحفظ
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: const Color(0xFF121212), // خلفية داكنة فاخرة
appBar: AppBar(
title: const Text(
'إضافة ملاحظة سرية جديدة',
style: TextStyle(color: Colors.white, fontSize: 18),
),
backgroundColor: const Color(0xFF1E1E1E),
iconTheme: const IconThemeData(color: Colors.tealAccent),
elevation: 0,
),
body: Padding(
padding: const EdgeInsets.all(20.0),
child: Column(
children: [
// حقل عنوان الملاحظة
TextField(
controller: _titleController,
style: const TextStyle(color: Colors.white, fontSize: 16),
decoration: InputDecoration(
labelText: 'عنوان الملاحظة',
labelStyle: const TextStyle(color: Colors.grey),
prefixIcon: const Icon(Icons.title, color: Colors.tealAccent),
filled: true,
fillColor: const Color(0xFF1E1E1E),
enabledBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
borderSide: const BorderSide(color: Colors.white24),
),
focusedBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
borderSide: const BorderSide(color: Colors.tealAccent),
),
),
),
const SizedBox(height: 20),

// حقل محتوى الملاحظة السرية
Expanded(
child: TextField(
controller: _contentController,
maxLines: null,
expands: true,
textAlignVertical: TextAlignVertical.top,
style: const TextStyle(color: Colors.white, fontSize: 16),
decoration: InputDecoration(
labelText: 'محتوى الملاحظة السرية...',
labelStyle: const TextStyle(color: Colors.grey),
alignLabelWithHint: true,
filled: true,
fillColor: const Color(0xFF1E1E1E),
enabledBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
borderSide: const BorderSide(color: Colors.white24),
),
focusedBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
borderSide: const BorderSide(color: Colors.tealAccent),
),
),
),
),
const SizedBox(height: 20),
  // زر الحفظ والتشفير
  SizedBox(
    width: double.infinity,
    height: 50,
    child: ElevatedButton.icon(
      onPressed: _saveNote,
      icon: const Icon(Icons.lock_rounded, color: Colors.white),
      label: const Text(
        'حفظ وتشفر الملاحظة',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  ),
],
),
),
);
}
}