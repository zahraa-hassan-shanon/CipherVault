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
backgroundColor: const Color(0xFF1E1E1E),
shape: const RoundedRectangleBorder(
borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
),
builder: (context) => Padding(
padding: const EdgeInsets.all(24.0),
child: Column(
mainAxisSize: MainAxisSize.min,
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Expanded(
child: Text(
title,
style: const TextStyle(
color: Colors.tealAccent,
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
const Divider(color: Colors.white24),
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
height: 1.5,
),
),
),
),
const SizedBox(height: 24),
SizedBox(
width: double.infinity,
height: 48,
child: ElevatedButton.icon(
onPressed: () async {
await ClipboardService.copyAndSecure(content);
if (!context.mounted) return;
Navigator.pop(context);
ScaffoldMessenger.of(this.context).showSnackBar(
SnackBar(
content: Text(AppTranslations.tr('copied_secure_msg')),
backgroundColor: Colors.teal,
),
);
},
icon: const Icon(Icons.copy_all, color: Colors.black),
label: Text(
AppTranslations.tr('copy_secure_btn'),
style: const TextStyle(
color: Colors.black,
fontWeight: FontWeight.bold,
),
),
style: ElevatedButton.styleFrom(
backgroundColor: Colors.tealAccent,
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
backgroundColor: const Color(0xFF121212),
appBar: AppBar(
title: _isSearching
? TextField(
controller: _searchController,
autofocus: true,
style: const TextStyle(color: Colors.white, fontSize: 16),
decoration: InputDecoration(
hintText: AppTranslations.tr('search_notes'),
hintStyle: const TextStyle(color: Colors.grey),
border: InputBorder.none,
),
onChanged: (value) {
setState(() {
_searchQuery = value.toLowerCase();
});
},
)
: Text(
AppTranslations.tr('vault_title'),
style: const TextStyle(color: Colors.white, fontSize: 18),
),
backgroundColor: const Color(0xFF1E1E1E),
automaticallyImplyLeading: false,
elevation: 0,
actions: [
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
if (!widget.isDecoy)
IconButton(
icon: const Icon(Icons.settings, color: Colors.tealAccent),
onPressed: () async{
  await Navigator.push(
context,
MaterialPageRoute(builder: (context) => const SettingsScreen()),
);
  if (mounted){
    setState(() {

    });
  }
},
),
],
),
body: ValueListenableBuilder(
valueListenable: notesBox.listenable(),
builder: (context, Box box, _) {
if (box.isEmpty) {
return Center(
child: Text(
AppTranslations.tr('no_notes'),
textAlign: TextAlign.center,
style: const TextStyle(color: Colors.grey, fontSize: 16),
),
);
}

return FutureBuilder<List<Map<String, dynamic>>>(
future: _getDecryptedNotes(box),
builder: (context, snapshot) {
if (!snapshot.hasData) {
return const Center(
child: CircularProgressIndicator(color: Colors.tealAccent),
);
}

final notes = snapshot.data!;

if (notes.isEmpty) {
return Center(
child: Text(
AppTranslations.tr('no_search_results'),
style: const TextStyle(color: Colors.grey, fontSize: 16),
),
);
}

return ListView.builder(
itemCount: notes.length,
padding: const EdgeInsets.all(16),
itemBuilder: (context, index) {
final note = notes[index];
return Card(
color: const Color(0xFF1E1E1E),
margin: const EdgeInsets.symmetric(vertical: 8),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12),
side: const BorderSide(color: Colors.white12),
),
child: ListTile(
onTap: () => _showNoteDetails(note['title'], note['content']),
contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
title: Text(
note['title'],
style: const TextStyle(
color: Colors.tealAccent,
fontWeight: FontWeight.bold,
fontSize: 16,
),
),
subtitle: Padding(
padding: const EdgeInsets.only(top: 6.0),
child: Text(
note['content'],
maxLines: 2,
overflow: TextOverflow.ellipsis,
style: const TextStyle(color: Colors.white70, fontSize: 14),
),
),
trailing: IconButton(
  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
  onPressed: () => _deleteNote(note['realIndex']),
),
),
);
},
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
        MaterialPageRoute(
          builder: (context) => AddNoteScreen(isDecoy: widget.isDecoy),
        ),
      );
    },
  ),
);
}
}