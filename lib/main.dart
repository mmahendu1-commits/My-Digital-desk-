import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'documents.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(Desk(prefs));
}

const blue = Color(0xFF0847A6);

const names = [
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
  'Daily Planner',
  'Scholarships'
];

const hindiNames = [
  'नोटपैड',
  'मेरी प्रोफाइल',
  'अध्ययन सामग्री',
  'दस्तावेज',
  'करेंट अफेयर्स',
  'सरकारी भर्ती',
  'प्राइवेट नौकरी',
  'खेल प्रतियोगिता',
  'कोर्स',
  'टेस्ट सीरीज',
  'ग्रुप',
  'दैनिक योजना',
  'छात्रवृत्ति'
];

const icons = [
  Icons.edit_note,
  Icons.person,
  Icons.school,
  Icons.folder,
  Icons.newspaper,
  Icons.account_balance,
  Icons.work,
  Icons.directions_run,
  Icons.menu_book,
  Icons.quiz,
  Icons.groups,
  Icons.calendar_month,
  Icons.workspace_premium
];

const colors = [
  Colors.blue,
  Colors.indigo,
  Colors.teal,
  Colors.orange,
  Colors.red,
  Colors.blue,
  Colors.brown,
  Colors.green,
  Colors.purple,
  Colors.deepPurple,
  Colors.cyan,
  Colors.pink,
  Colors.amber
];

class Desk extends StatefulWidget {
  final SharedPreferences prefs;

  const Desk(this.prefs, {super.key});

  @override
  State<Desk> createState() => _DeskState();
}

class _DeskState extends State<Desk> {
  bool dark = false;
  bool hindi = false;

  @override
  void initState() {
    super.initState();
    dark = widget.prefs.getBool('darkMode') ?? false;
    hindi = widget.prefs.getBool('hindiMode') ?? false;
  }

  void changeTheme() {
    setState(() => dark = !dark);
    widget.prefs.setBool('darkMode', dark);
  }

  void changeLanguage() {
    setState(() => hindi = !hindi);
    widget.prefs.setBool('hindiMode', hindi);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Digital Desk',
      debugShowCheckedModeBanner: false,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        scaffoldBackgroundColor: const Color(0xFFF1F5FC),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          brightness: Brightness.dark,
        ),
      ),
      home: Home(
        prefs: widget.prefs,
        hindi: hindi,
        dark: dark,
        changeTheme: changeTheme,
        changeLanguage: changeLanguage,
      ),
    );
  }
}

class Home extends StatefulWidget {
  final SharedPreferences prefs;
  final bool hindi;
  final bool dark;
  final VoidCallback changeTheme;
  final VoidCallback changeLanguage;

  const Home({
    super.key,
    required this.prefs,
    required this.hindi,
    required this.dark,
    required this.changeTheme,
    required this.changeLanguage,
  });

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int selected = 0;
  String search = '';

  String tr(String en, String hi) {
    return widget.hindi ? hi : en;
  }

  void openSection(int i) {
        if (i == 3 || i == 13) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DocumentsPage(
            hindi: widget.hindi,
            study: i == 13,
          ),
        ),
      );
      return;
        }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => [0, 1, 2, 11].contains(i)
            ? Entries(
                widget.prefs,
                names[i],
                widget.hindi ? hindiNames[i] : names[i],
                widget.hindi,
              )
            : Scaffold(
                appBar: AppBar(
                  title: Text(
                    widget.hindi ? hindiNames[i] : names[i],
                  ),
                ),
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          icons[i],
                          size: 70,
                          color: colors[i],
                        ),
                        const SizedBox(height: 20),
                        Text(
                          tr(
                            'Coming Soon',
                            'जल्द उपलब्ध होगा',
                          ),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          tr(
                            'This feature is not connected yet.',
                            'यह सुविधा अभी सक्रिय नहीं है।',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = <List<int>>[
      List.generate(names.length, (i) => i),
      [0, 2, 8, 9, 12],
      [4, 5, 6],
      [7],
      [10],
    ];

    final visible = tabs[selected].where((i) {
      return names[i].toLowerCase().contains(
                search.toLowerCase(),
              ) ||
          hindiNames[i].contains(search);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: blue,
        foregroundColor: Colors.white,
        title: const Text(
          'My Digital Desk',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(
                    tr('Notifications', 'सूचनाएँ'),
                  ),
                  content: Text(
                    tr(
                      'No new notifications.',
                      'कोई नई सूचना नहीं है।',
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () => openSection(1),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: blue),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.school,
                    color: Colors.white,
                    size: 55,
                  ),
                  Text(
                    'MDD',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'My Digital Desk',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(tr('My Profile', 'मेरी प्रोफाइल')),
              onTap: () {
                Navigator.pop(context);
                openSection(1);
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode),
              title: Text(tr('Dark Mode', 'डार्क मोड')),
              value: widget.dark,
              onChanged: (_) => widget.changeTheme(),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.language),
              title: const Text('हिंदी / English'),
              value: widget.hindi,
              onChanged: (_) => widget.changeLanguage(),
            ),
            const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('My Digital Desk'),
              subtitle: Text('Prototype V1.1'),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0847A6),
                  Color(0xFF2788E8),
                ],
              ),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('Welcome to MDD!', 'MDD में आपका स्वागत है!'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  tr(
                    'Your Life, Your Career, One Desk.',
                    'आपका जीवन, आपका करियर, एक डेस्क।',
                  ),
                  style: const TextStyle(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  onChanged: (value) {
                    setState(() => search = value);
                  },
                  decoration: InputDecoration(
                    hintText: tr(
                      'Search features...',
                      'सुविधाएँ खोजें...',
                    ),
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Theme.of(context)
                        .colorScheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? Center(
                    child: Text(
                      tr('No results', 'कोई परिणाम नहीं'),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 8,
                      childAspectRatio: 0.95,
                    ),
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final i = visible[index];
                      return Card(
                        elevation: 2,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => openSection(i),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                Icon(
                                  icons[i],
                                  size: 32,
                                  color: colors[i],
                                ),
                                const SizedBox(height: 9),
                                Flexible(
                                  child: Text(
                                    widget.hindi
                                        ? hindiNames[i]
                                        : names[i],
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (i) {
          setState(() => selected = i);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home),
            label: tr('Home', 'होम'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book),
            label: tr('Study', 'पढ़ाई'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.work),
            label: tr('Jobs', 'भर्ती'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.directions_run),
            label: tr('Sports', 'खेल'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.groups),
            label: tr('Groups', 'ग्रुप'),
          ),
        ],
      ),
    );
  }
}

class Entries extends StatefulWidget {
  final SharedPreferences prefs;
  final String section;
  final String title;
  final bool hindi;

  const Entries(
    this.prefs,
    this.section,
    this.title,
    this.hindi, {
    super.key,
  });

  @override
  State<Entries> createState() => _EntriesState();
}

class _EntriesState extends State<Entries> {
  late List<Map<String, dynamic>> items;

  String tr(String en, String hi) {
    return widget.hindi ? hi : en;
  }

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
      text: index == null ? '' : items[index]['title'],
    );
    final body = TextEditingController(
      text: index == null ? '' : items[index]['body'],
    );

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          index == null
              ? tr('New Entry', 'नई एंट्री')
              : tr('Edit Entry', 'संपादन करें'),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: InputDecoration(
                  labelText: tr('Title', 'शीर्षक'),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: body,
                maxLines: 8,
                decoration: InputDecoration(
                  labelText: tr('Details', 'विवरण'),
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('Cancel', 'रद्द करें')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('Save', 'सेव करें')),
          ),
        ],
      ),
    );

    if (result == true &&
        mounted &&
        title.text.trim().isNotEmpty) {
      setState(() {
        final entry = {
          'title': title.text.trim(),
          'body': body.text,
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: blue,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => edit(),
        icon: const Icon(Icons.add),
        label: Text(tr('Add', 'जोड़ें')),
      ),
      body: items.isEmpty
          ? Center(
              child: Text(
                tr(
                  'Tap Add to create an entry.',
                  'नई एंट्री जोड़ने के लिए Add दबाएँ।',
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              itemBuilder: (context, i) => Card(
                child: ListTile(
                  title: Text(items[i]['title']),
                  subtitle: Text(
                    items[i]['body'],
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => edit(i),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    onPressed: () async {
                      final yes = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(
                            tr(
                              'Delete entry?',
                              'एंट्री हटाएँ?',
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(ctx, false),
                              child: Text(
                                tr('Cancel', 'रद्द करें'),
                              ),
                            ),
                            FilledButton(
                              onPressed: () =>
                                  Navigator.pop(ctx, true),
                              child: Text(
                                tr('Delete', 'हटाएँ'),
                              ),
                            ),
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
            ),
    );
  }
}
