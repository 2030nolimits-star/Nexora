import 'package:flutter/material.dart';
import '../models/user_data.dart';
import '../models/bookmark.dart';

class BookmarksScreen extends StatefulWidget {
  final UserData userData;
  final VoidCallback onUpdate;

  const BookmarksScreen({
    super.key,
    required this.userData,
    required this.onUpdate,
  });

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  Future<void> _showAddBookmarkDialog() async {
    final titleController = TextEditingController();
    final urlController = TextEditingController();
    final descController = TextEditingController();
    String category = 'General';

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1A1A1F),
          title: const Text(
            'Add Bookmark',
            style: TextStyle(color: Colors.white),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    hintText: 'Title',
                    filled: true,
                    fillColor: Color(0xFF2A2A2F),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: urlController,
                  decoration: const InputDecoration(
                    hintText: 'URL',
                    filled: true,
                    fillColor: Color(0xFF2A2A2F),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(
                    hintText: 'Description',
                    filled: true,
                    fillColor: Color(0xFF2A2A2F),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  dropdownColor: const Color(0xFF2A2A2F),
                  items: ['General', 'Dev', 'Learn', 'Design']
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(
                            c,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setDialogState(() => category = v!),
                  decoration: const InputDecoration(
                    filled: true,
                    fillColor: Color(0xFF2A2A2F),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (titleController.text.isNotEmpty &&
                    urlController.text.isNotEmpty) {
                  final bookmark = Bookmark(
                    title: titleController.text,
                    url: urlController.text,
                    description: descController.text,
                    category: category,
                  );
                  setState(() {
                    widget.userData.bookmarks.add(bookmark);
                    widget.onUpdate();
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Bookmarks',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...widget.userData.bookmarks.map(
            (bookmark) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              color: const Color(0xFF1A1A1F),
              child: ListTile(
                leading: const Icon(Icons.bookmark, color: Colors.blue),
                title: Text(bookmark.title),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bookmark.url,
                      style: const TextStyle(color: Colors.blueAccent),
                    ),
                    if (bookmark.description.isNotEmpty)
                      Text(
                        bookmark.description,
                        style: const TextStyle(color: Colors.grey),
                      ),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    setState(() {
                      widget.userData.bookmarks.remove(bookmark);
                      widget.onUpdate();
                    });
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddBookmarkDialog,
        backgroundColor: const Color(0xFF9333EA),
        child: const Icon(Icons.add),
      ),
    );
  }
}
