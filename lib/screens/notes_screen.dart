import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'add_note_screen.dart';
import '../security/inactivity_timer.dart';
import 'lock_screen.dart';
import 'setting_screen.dart';

class NotesScreen extends StatefulWidget {
  final bool isDecoy;
  const NotesScreen({super.key, this.isDecoy = false});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
late Box notesBox;
String _searchQuery = ''; // متغير لتخزين نص البحث
bool _isSearching = false; // حالة تفعيل البحث
final TextEditingController _searchController = TextEditingController();

@override
void initState() {
super.initState();
notesBox = Hive.box('secure_notes');
}

@override
void dispose() {
_searchController.dispose();
super.dispose();
}

void _deleteNote(int index) {
notesBox.deleteAt(index);
}

@override
Widget build(BuildContext context) {
return InactivityTimer(
timeoutSeconds: 45,
onTimeout: () {
Navigator.of(context).pushAndRemoveUntil(
MaterialPageRoute(builder: (context) => const LockScreen()),
(route) => false,
);
},
child: Scaffold(
backgroundColor: const Color(0xFF121212),
appBar: AppBar(
title: _isSearching
? TextField(
controller: _searchController,
autofocus: true,
style: const TextStyle(color: Colors.white, fontSize: 16),
decoration: const InputDecoration(
hintText: 'ابحث في الملاحظات...',
hintStyle: TextStyle(color: Colors.grey),
border: InputBorder.none,
),
onChanged: (value) {
setState(() {
_searchQuery = value.toLowerCase();
});
},
)
: const Text(
'خزنة الملاحظات المشفرة',
style: TextStyle(color: Colors.white, fontSize: 18),
),
backgroundColor: const Color(0xFF1E1E1E),
automaticallyImplyLeading: false,
elevation: 0,
actions: [
// زر البحث / الإغلاق
IconButton(
icon: Icon(_isSearching ? Icons.close : Icons.search, color: Colors.tealAccent),
onPressed: () {
setState(() {
_isSearching = !_isSearching;
if (!_isSearching) {
_searchQuery = '';
_searchController.clear();
}
});
},
),

// زر الإعدادات (مستقل وبجانب زر البحث)
IconButton(
icon: const Icon(Icons.settings, color: Colors.tealAccent),
onPressed: () {
Navigator.push(
context,
MaterialPageRoute(builder: (context) => const SettingsScreen()),
);
},
),
],
),
body: ValueListenableBuilder(
valueListenable: notesBox.listenable(),
builder: (context, Box box, _) {
if (box.isEmpty) {
return const Center(
child: Text(
'لا توجد ملاحظات حتى الآن.\nاضغط على زر (+) لإضافة ملاحظة جديدة.',
textAlign: TextAlign.center,
style: TextStyle(color: Colors.grey, fontSize: 16),
),
);
}

// فلترة الملاحظات بناءً على نص البحث
final allKeys = box.keys.toList();
final filteredKeys = allKeys.where((key) {
final noteData = box.get(key);
String title = 'ملاحظة سرية';
String content = '';
if (noteData is Map) {
  title = noteData['title'] ?? 'بدون عنوان';
  content = noteData['content'] ?? '';
} else {
  content = noteData.toString();
}

return title.toLowerCase().contains(_searchQuery) ||
    content.toLowerCase().contains(_searchQuery);
}).toList();

  if (filteredKeys.isEmpty) {
    return const Center(
      child: Text(
        'لا توجد نتائج مطابقة لبحثك.',
        style: TextStyle(color: Colors.grey, fontSize: 16),
      ),
    );
  }

  return ListView.builder(
    itemCount: filteredKeys.length,
    padding: const EdgeInsets.all(16),
    itemBuilder: (context, index) {
      final key = filteredKeys[index];
      final noteData = box.get(key);
      // الحصول على الفهرس الحقيقي للحذف الصحيح من الصندوق
      final realIndex = box.keys.toList().indexOf(key);

      String title = 'ملاحظة سرية';
      String content = '';

      if (noteData is Map) {
        title = noteData['title'] ?? 'بدون عنوان';
        content = noteData['content'] ?? '';
      } else {
        content = noteData.toString();
      }

      return Card(
        color: const Color(0xFF1E1E1E),
        margin: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Colors.white12),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          title: Text(
            title,
            style: const TextStyle(
              color: Colors.tealAccent,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6.0),
            child: Text(
              content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _deleteNote(realIndex),
          ),
        ),
      );
    },
  );
},
),
  floatingActionButton: FloatingActionButton(
    backgroundColor: Colors.teal.shade700,
    child: const Icon(Icons.add, color: Colors.white),
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AddNoteScreen()),
      );
    },
  ),
),
);
}
}