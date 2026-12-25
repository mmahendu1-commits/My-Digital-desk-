import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:open_filex/open_filex.dart';

class DocumentsPage extends StatefulWidget {
  final bool hindi;
  final bool study;

  const DocumentsPage({
    super.key,
    this.hindi = false,
    this.study = false,
  });

  @override
  State<DocumentsPage> createState() =>
      _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  List<File> files = [];
  String search = '';
  bool busy = false;

  String tr(String en, String hi) {
    return widget.hindi ? hi : en;
  }

  @override
  void initState() {
    super.initState();
    loadFiles();
  }

  Future<Directory> getFolder() async {
    final root = await getApplicationDocumentsDirectory();

    final folder = Directory(
      p.join(
        root.path,
        widget.study ? 'study_material' : 'documents',
      ),
    );

    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    return folder;
  }

  void message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> loadFiles() async {
    try {
      final folder = await getFolder();

      final list = await folder
          .list()
          .where((item) => item is File)
          .cast<File>()
          .toList();

      list.sort(
        (a, b) => p.basename(a.path)
            .compareTo(p.basename(b.path)),
      );

      if (mounted) {
        setState(() => files = list);
      }
    } catch (e) {
      message(tr(
        'Unable to load files',
        'फाइलें नहीं खुल सकीं',
      ));
    }
  }

  Future<void> addFiles() async {
    if (busy) return;

    setState(() => busy = true);

    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'jpg',
          'jpeg',
          'png',
          'doc',
          'docx',
          'txt',
          'ppt',
          'pptx',
          'xlsx',
        ],
      );

      if (result == null) return;

      final folder = await getFolder();
      int saved = 0;

      for (final item in result.files) {
        if (item.path == null) continue;

        final name = p.basename(item.name);
        final extension = p.extension(name);
        final base = p.basenameWithoutExtension(name);

        String destination = p.join(folder.path, name);

        int count = 1;

        while (await File(destination).exists()) {
          destination = p.join(
            folder.path,
            '${base}_$count$extension',
          );
          count++;
        }

        await File(item.path!).copy(destination);
        saved++;
      }

      await loadFiles();

      message(tr(
        '$saved files saved',
        '$saved फाइलें सेव हुईं',
      ));
    } catch (e) {
      await loadFiles();

      message(tr(
        'Unable to complete import',
        'फाइल इम्पोर्ट पूरा नहीं हुआ',
      ));
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  Future<void> openFile(File file) async {
    try {
      final result = await OpenFilex.open(file.path);

      if (result.type != ResultType.done) {
        message(tr(
          'No suitable viewer or unable to open file',
          'फाइल खोलने में समस्या हुई',
        ));
      }
    } catch (e) {
      message(tr(
        'Unable to open file',
        'फाइल नहीं खुल सकी',
      ));
    }
  }

  Future<void> deleteFile(File file) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          tr('Delete file?', 'फाइल हटाएँ?'),
        ),
        content: Text(p.basename(file.path)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('Cancel', 'रद्द करें')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('Delete', 'हटाएँ')),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      try {
        await file.delete();
        await loadFiles();

        message(tr(
          'File deleted',
          'फाइल हटा दी गई',
        ));
      } catch (e) {
        message(tr(
          'Unable to delete file',
          'फाइल नहीं हट सकी',
        ));
      }
    }
  }

  IconData fileIcon(String name) {
    final ext = p.extension(name).toLowerCase();

    if (ext == '.pdf') {
      return Icons.picture_as_pdf;
    }

    if (['.jpg', '.jpeg', '.png'].contains(ext)) {
      return Icons.image;
    }

    return Icons.description;
  }

  @override
  Widget build(BuildContext context) {
    final visible = files.where((file) {
      return p.basename(file.path)
          .toLowerCase()
          .contains(search.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0847A6),
        foregroundColor: Colors.white,
        title: Text(
          widget.study
              ? tr('Study Material', 'अध्ययन सामग्री')
              : tr('My Documents', 'मेरे दस्तावेज'),
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: busy ? null : addFiles,
        icon: const Icon(Icons.add),
        label: Text(
          tr('Add Files', 'फाइल जोड़ें'),
        ),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (value) {
                setState(() => search = value);
              },
              decoration: InputDecoration(
                hintText: tr(
                  'Search files...',
                  'फाइल खोजें...',
                ),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              tr(
                'Total Files: ${files.length}',
                'कुल फाइलें: ${files.length}',
              ),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          if (busy)
            const LinearProgressIndicator(),

          Expanded(
            child: visible.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.folder_open,
                          size: 85,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 15),
                        Text(
                          tr(
                            'No files found',
                            'कोई फाइल नहीं मिली',
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(
                      left: 10,
                      right: 10,
                      bottom: 90,
                    ),
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final file = visible[index];
                      final name = p.basename(file.path);

                      return Card(
                        child: ListTile(
                          leading: Icon(
                            fileIcon(name),
                            size: 35,
                            color: Colors.blue,
                          ),
                          title: Text(name),
                          subtitle: Text(
                            tr(
                              'Tap to open',
                              'खोलने के लिए दबाएँ',
                            ),
                          ),
                          onTap: busy
                              ? null
                              : () => openFile(file),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            onPressed: busy
                                ? null
                                : () => deleteFile(file),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
