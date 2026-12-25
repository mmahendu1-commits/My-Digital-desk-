import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(Desk(prefs));
}

class Desk extends StatelessWidget {
  final SharedPreferences prefs;
  const Desk(this.prefs, {super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'My Digital Desk',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue.shade800,
      ),
      useMaterial3: true,
    ),
    home: Home(prefs),
  );
}

class Home extends StatelessWidget {
  final SharedPreferences prefs;
  const Home(this.prefs, {super.key});

  static const names = [
    'Notepad',
    'My Profile',
    'Study Notes',
    'Documents',
    'Current Affairs',
    'Government Jobs',
    'Private Jobs',
    'Sports Events',
    'Courses',
    'Test Series',
    'Groups',
    'Daily Planner'
  ];

  static const icons = [
    Icons.edit_note,
    Icons.person,
    Icons.school,
    Icons.folder,
    Icons.newspaper,
    Icons.account_balance,
    Icons.work,
    Icons.sports,
    Icons.menu_book,
    Icons.quiz,
    Icons.groups,
    Icons.calendar_month
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('My Digital Desk'),
    ),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your life. Your career. One desk.',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.5,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: names.length,
              itemBuilder: (context, i) => Card(
                child: InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          [0, 1, 2, 11].contains(i)
                              ? Entries(prefs, names[i])
                              : Scaffold(
                                  appBar: AppBar(
                                    title: Text(names[i]),
                                  ),
                                  body: const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(24),
                                      child: Text(
                                        'Coming in a future version. This feature is not connected yet.',
                                      ),
                                    ),
                                  ),
                                ),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icons[i],
                        size: 32,
                        color: Colors.blue.shade800,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        names[i],
                        textAlign: TextAlign.center,
                      )
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    ),
  );
}

class Entries extends StatefulWidget {
  final SharedPreferences prefs;
  final String section;

  const Entries(this.prefs, this.section, {super.key});

  @override
  State<Entries> createState() => _EntriesState();
}

class _EntriesState extends State<Entries> {
  late List<Map<String, dynamic>> items;

  @override
  void initState() {
    super.initState();
    items = (jsonDecode(
      widget.prefs.getString(widget.section) ?? '[]',
    ) as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<void> save() async {
    await widget.prefs.setString(
      widget.section,
      jsonEncode(items),
    );
  }

  Future<void> edit([int? index]) async {
    final title = TextEditingController(
      text: index == null ? '' : items[index]['title'] as String,
    );

    final body = TextEditingController(
      text: index == null ? '' : items[index]['body'] as String,
    );

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(index == null ? 'New entry' : 'Edit entry'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(
                  labelText: 'Title',
                ),
              ),
              TextField(
                controller: body,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Details',
                ),
              )
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          )
        ],
      ),
    );

    if (result == true &&
        mounted &&
        title.text.trim().isNotEmpty) {
      setState(() {
        final entry = {
          'title': title.text.trim(),
          'body': body.text
        };

        if (index == null) {
          items.add(entry);
        } else {
          items[index] = entry;
        }
      });

      await save();
    }

    title.dispose();
    body.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.section),
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: () => edit(),
      child: const Icon(Icons.add),
    ),
    body: items.isEmpty
        ? const Center(
            child: Text('No entries yet. Tap + to add.'),
          )
        : ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, i) => ListTile(
              title: Text(items[i]['title']),
              subtitle: Text(
                items[i]['body'],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => edit(i),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete entry?'),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(ctx, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () =>
                              Navigator.pop(ctx, true),
                          child: const Text('Delete'),
                        )
                      ],
                    ),
                  );

                  if (yes == true && mounted) {
                    setState(() => items.removeAt(i));
                    await save();
                  }
                },
              ),
            ),
          ),
  );
}
