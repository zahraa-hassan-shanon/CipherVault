import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../security/crypto_helper.dart';
import '../security/clipboard_service.dart';
import 'add_note_screen.dart';
import 'setting_screen.dart';
import 'app_translations.dart';

class NotesScreen extends StatefulWidget {
final bool isDecoy;
const NotesScreen({super.key, this.isDecoy = false});

@override
State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
late Box notesBox;
String _searchQuery = '';
bool _isSearching = false;
final TextEditingController _searchController = TextEditingController();

// ألوان التصميم الموحدة مع شاشة القفل
static const Color _bgColor = Color(0xFF0E1311);
static const Color _cardColor = Color(0xFF1A221F);
static const Color _accentColor = Color(0xFF4ADE80);

@override
void initState() {
super.initState();
final boxName = widget.isDecoy ? 'decoy_notes' : 'secure_notes';
notesBox = Hive.box(boxName);
}

@override
void dispose() {
_searchController.dispose();
super.dispose();
}

void _deleteNote(int index) {
notesBox.deleteAt(index);
}

// عرض محتوى الملاحظة بالكامل مع زر النسخ الآمن
void _showNoteDetails(String title, String content) {
showModalBottomSheet(
context: context,
isScrollControlled: true,
backgroundColor: _cardColor,
shape: const RoundedRectangleBorder(
borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
),
builder: (context) => Padding(
padding: const EdgeInsets.all(24.0),
child: Column(
mainAxisSize: MainAxisSize.min,
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Center(
child: Container(
width: 40,
height: 4,
margin: const EdgeInsets.only(bottom: 16),
decoration: BoxDecoration(
color: Colors.white24,
borderRadius: BorderRadius.circular(10),
),
),
),
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Expanded(
child: Text(
title,
style: const TextStyle(
color: _accentColor,
fontSize: 20,
fontWeight: FontWeight.bold,
),
),
),
IconButton(
icon: const Icon(Icons.close, color: Colors.grey),
onPressed: () => Navigator.pop(context),
),
],
),
const Divider(color: Colors.white12),
const SizedBox(height: 12),
ConstrainedBox(
constraints: BoxConstraints(
maxHeight: MediaQuery.of(context).size.height * 0.5,
),
child: SingleChildScrollView(
child: Text(
content,
style: const TextStyle(
color: Colors.white,
fontSize: 16,
height: 1.6,
),
),
),
),
const SizedBox(height: 24),
SizedBox(
width: double.infinity,
height: 50,
child: ElevatedButton.icon(
onPressed: () async {
final messenger = ScaffoldMessenger.of(context);
final navigator = Navigator.of(context);
await ClipboardService.copyAndSecure(content);
navigator.pop();
messenger.showSnackBar(
SnackBar(
content: Text(AppTranslations.tr('copied_secure_msg')),
backgroundColor: const Color(0xFF15803D),
behavior: SnackBarBehavior.floating,
),
);
},
icon: const Icon(Icons.copy_all, color: Colors.black),
label: Text(
AppTranslations.tr('copy_secure_btn'),
style: const TextStyle(
color: Colors.black,
fontWeight: FontWeight.bold,
fontSize: 15,
),
),
style: ElevatedButton.styleFrom(
backgroundColor: _accentColor,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(14),
),
),
),
),
],
),
),
);
}

Future<List<Map<String, dynamic>>> _getDecryptedNotes(Box box) async {
List<Map<String, dynamic>> decryptedList = [];
final allKeys = box.keys.toList();

for (int i = 0; i < allKeys.length; i++) {
final key = allKeys[i];
final noteData = box.get(key);
String title = AppTranslations.tr('secret_note');
String content = '';

if (noteData is Map) {
try {
title = await CryptoHelper.decryptText(noteData['title'] ?? '');
} catch (_) {
title = noteData['title'] ?? AppTranslations.tr('untitled');
}
try {
content = await CryptoHelper.decryptText(noteData['content'] ?? '');
} catch (_) {
content = noteData['content'] ?? '';
}
} else {
try {
content = await CryptoHelper.decryptText(noteData.toString());
} catch (_) {
content = noteData.toString();
}
}

if (title.isEmpty) title = AppTranslations.tr('untitled');

if (_searchQuery.isEmpty ||
title.toLowerCase().contains(_searchQuery) ||
content.toLowerCase().contains(_searchQuery)) {
decryptedList.add({
'realIndex': i,
'title': title,
'content': content,
});
}
}
return decryptedList;
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: _bgColor,
appBar: AppBar(
backgroundColor: _bgColor,
surfaceTintColor: Colors.transparent,
automaticallyImplyLeading: false,
elevation: 0,
title: _isSearching
? Container(
height: 42,
padding: const EdgeInsets.symmetric(horizontal: 14),
decoration: BoxDecoration(
color: _cardColor,
borderRadius: BorderRadius.circular(12),
border: Border.all(
color: _accentColor.withValues(alpha: 0.3),
),
),
child: TextField(
controller: _searchController,
autofocus: true,
style: const TextStyle(color: Colors.white, fontSize: 15),
decoration: InputDecoration(
hintText: AppTranslations.tr('search_notes'),
hintStyle: TextStyle(color: Colors.grey.shade500),
border: InputBorder.none,
icon: const Icon(Icons.search, color: _accentColor, size: 20),
),
onChanged: (value) {
setState(() {
_searchQuery = value.toLowerCase();
});
},
),
)
    : Text(
AppTranslations.tr('vault_title'),
style: const TextStyle(
color: Colors.white,
fontSize: 20,
fontWeight: FontWeight.bold,
),
),
actions: [
IconButton(
icon: Icon(
_isSearching ? Icons.close : Icons.search,
color: _accentColor,
),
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
if (!widget.isDecoy)
IconButton(
icon: const Icon(Icons.settings_outlined, color: _accentColor),
onPressed: () async {
await Navigator.push(
context,
MaterialPageRoute(
builder: (context) => const SettingsScreen()),
);
if (mounted) {
setState(() {});
}
},
),
const SizedBox(width: 4),
],
),
body: ValueListenableBuilder(
valueListenable: notesBox.listenable(),
builder: (context, Box box, _) {
if (box.isEmpty) {
return _buildEmptyState();
}

return FutureBuilder<List<Map<String, dynamic>>>(
future: _getDecryptedNotes(box),
builder: (context, snapshot) {
if (!snapshot.hasData) {
return const Center(
child: CircularProgressIndicator(color: _accentColor),
);
}

final notes = snapshot.data!;

if (notes.isEmpty) {
return Center(
child: Text(
AppTranslations.tr('no_search_results'),
style: TextStyle(color: Colors.grey.shade400, fontSize: 16),
),
);
}

return Center(
child: ConstrainedBox(
constraints: const BoxConstraints(maxWidth: 800),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
// شارة التشفير العلوية AES-256
Padding(
padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
child: Container(
padding: const EdgeInsets.symmetric(
horizontal: 10, vertical: 5),
decoration: BoxDecoration(
color: _cardColor,
borderRadius: BorderRadius.circular(8),
border: Border.all(
color: _accentColor.withValues(alpha: 0.2),
),
),
child: Row(
mainAxisSize: MainAxisSize.min,
children: [
const Icon(Icons.lock,
size: 13, color: _accentColor),
const SizedBox(width: 6),
Text(
'AES-256 Encrypted',
style: TextStyle(
color: Colors.grey.shade300,
fontSize: 11,
fontWeight: FontWeight.w500,
),
),
],
),
),
),
// شبكة بطاقات الملاحظات
Expanded(
child: GridView.builder(
padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
gridDelegate:
const SliverGridDelegateWithMaxCrossAxisExtent(
maxCrossAxisExtent: 260,
mainAxisSpacing: 12,
crossAxisSpacing: 12,
childAspectRatio: 1.05,
),
itemCount: notes.length,
itemBuilder: (context, index) {
final note = notes[index];
return _buildNoteCard(note);
},
),
),
],
),
),
);
},
);
},
),
// زر الإضافة الأنيق بحواف ناعمة وأيقونة القلم
floatingActionButton: Container(
decoration: BoxDecoration(
borderRadius: BorderRadius.circular(18),
boxShadow: [
BoxShadow(
color: _accentColor.withValues(alpha: 0.12),
blurRadius: 10,
spreadRadius: 1,
),
],
),
child: FloatingActionButton(
backgroundColor: _accentColor,
foregroundColor: _bgColor,
elevation: 0,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(18),
),
child: const Icon(Icons.edit_note_rounded, size: 30),
onPressed: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (context) => AddNoteScreen(isDecoy: widget.isDecoy),
),
);
},
),
),
);
}
Widget _buildNoteCard(Map<String, dynamic> note) {
return Material(
color: _cardColor,
borderRadius: BorderRadius.circular(18),
child: InkWell(
borderRadius: BorderRadius.circular(18),
onTap: () => _showNoteDetails(note['title'], note['content']),
child: Container(
padding: const EdgeInsets.all(16),
decoration: BoxDecoration(
borderRadius: BorderRadius.circular(18),
border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Expanded(
child: Text(
note['title'],
maxLines: 1,
overflow: TextOverflow.ellipsis,
style: const TextStyle(
color: Colors.white,
fontWeight: FontWeight.bold,
fontSize: 16,
),
),
),
InkWell(
borderRadius: BorderRadius.circular(20),
onTap: () => _deleteNote(note['realIndex']),
child: Padding(
padding: const EdgeInsets.all(2.0),
child: Icon(
Icons.delete_outline,
size: 18,
color: Colors.redAccent.withValues(alpha: 0.8),
),
),
),
],
),
const SizedBox(height: 10),
Expanded(
child: Text(
note['content'],
maxLines: 4,
overflow: TextOverflow.ellipsis,
style: TextStyle(
color: Colors.grey.shade400,
fontSize: 13,
height: 1.45,
),
),
),
const SizedBox(height: 8),
Row(
children: [
Icon(
Icons.shield_outlined,
size: 12,
color: _accentColor.withValues(alpha: 0.8),
),
const SizedBox(width: 4),
Text(
'Encrypted',
style: TextStyle(
color: _accentColor.withValues(alpha: 0.85),
fontSize: 11,
fontWeight: FontWeight.w500,
),
),
],
),
],
),
),
),
);
}
Widget _buildEmptyState() {
return Center(
child: Padding(
padding: const EdgeInsets.all(32.0),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Container(
width: 84,
height: 84,
decoration: BoxDecoration(
shape: BoxShape.circle,
color: _accentColor.withValues(alpha: 0.1),
border: Border.all(
color: _accentColor.withValues(alpha: 0.25),
),
),
child: const Icon(
Icons.shield_outlined,
size: 40,
color: _accentColor,
),
),
const SizedBox(height: 20),
Text(
AppTranslations.tr('no_notes'),
textAlign: TextAlign.center,
style: TextStyle(
color: Colors.grey.shade300,
fontSize: 16,
height: 1.5,
),
),
],
),
),
);
}
}

