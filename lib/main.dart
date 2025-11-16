import 'package:flutter/material.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:convert';

String file_path = "";

Future<void> main() async {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TraceForge',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0a0e27),
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFF00ff41),
          secondary: const Color(0xFF00d4ff),
          surface: const Color(0xFF1a1f3a),
          background: const Color(0xFF0a0e27),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color(0xFF00ff41)),
          bodyMedium: TextStyle(color: Color(0xFFa0a0a0)),
        ),
      ),
      home: _TraceForgeHome(),
      routes: {'/makeDocumentation': (context) => _traceforgemakedocs()},
    );
  }
}

class _TraceForgeHome extends StatefulWidget {
  const _TraceForgeHome({Key? key}) : super(key: key);

  @override
  _HomeState createState() => _HomeState();
}

//Persistent app bar code
class _MainAppBar extends StatefulWidget {
  final Widget body;

  _MainAppBar({Key? key, required this.body}) : super(key: key);

  @override
  _MainAppBarState createState() => _MainAppBarState();
}

class _MainAppBarState extends State<_MainAppBar> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF1a1f3a),
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.security, color: Color(0xFF00ff41), size: 28),
            const SizedBox(width: 10),
            const Text(
              "TraceForge",
              style: TextStyle(
                color: Color(0xFF00ff41),
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(width: 300),
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => _TraceForgeHome(),
                  ),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF00ff41),
              ),
              child: const Text(
                "Home",
                style: TextStyle(
                  color: Color(0xFF00ff41),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(width: 50),
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => _traceforgemakedocs(),
                  ),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF00ff41),
              ),
              child: const Text(
                "Make Documentation",
                style: TextStyle(
                  color: Color(0xFF00ff41),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.settings, color: Color(0xFF00d4ff)),
            onPressed: () {},
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.account_circle, color: Color(0xFF00d4ff)),
          ),
        ],
      ),
      body: widget.body,
    );
  }
}

class _HomeState extends State<_TraceForgeHome> {
  bool isLoading = false;
  String list_of_md = "";

  Future<void> fetchMDs() async {
    setState(() {
      isLoading = true;
    });

    try {
      var GetListRequest = await http.get(
        Uri.parse('http://localhost:8080/getList'),
      );

      String body = GetListRequest.body
          .replaceAll("[", "")
          .replaceAll("]", "")
          .trim();

      // Format as newline-separated string for storage
      List<String> docs = body.isEmpty
          ? []
          : body.split(",").map((s) => s.trim()).toList();

      setState(() {
        list_of_md = docs.join("\n");
      });
    } catch (exception) {
      setState(() {
        list_of_md = "Error: $exception";
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Convert stored string → List<String>
  List<String> get parsedDocs {
    if (list_of_md.trim().isEmpty) return [];
    return list_of_md
        .split("\n")
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Future<void> _openDocumentation(String docpath) async {
    print("Opening documentation: $docpath");
    final result = await OpenFile.open(docpath);
  }

  @override
  Widget build(BuildContext context) {
    return _MainAppBar(
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF00ff41)),
            )
          : Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0a0e27),
                    Color(0xFF1a1f3a),
                    Color(0xFF0a0e27),
                  ],
                ),
              ),
              child: SingleChildScrollView(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 40),

                        /// FETCH BUTTON
                        ElevatedButton(
                          onPressed: fetchMDs,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1a1f3a),
                            foregroundColor: const Color(0xFF00ff41),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 35,
                              vertical: 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: const BorderSide(
                                color: Color(0xFF00ff41),
                                width: 2,
                              ),
                            ),
                          ),
                          child: const Text(
                            'Fetch Documentation Files',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.3,
                            ),
                          ),
                        ),

                        const SizedBox(height: 35),

                        /// LIST OF DOCS AREA
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1a1f3a),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF00d4ff),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00d4ff).withOpacity(0.4),
                                blurRadius: 25,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: parsedDocs.isEmpty
                              ? const Text(
                                  "No documentation files found.",
                                  style: TextStyle(
                                    color: Color(0xFFa0a0a0),
                                    fontSize: 16,
                                  ),
                                )
                              : Column(
                                  children: parsedDocs.map((docName) {
                                    return Container(
                                      margin: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      padding: const EdgeInsets.all(15),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0a0e27),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: const Color(0xFF00ff41),
                                          width: 1.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(
                                              0xFF00ff41,
                                            ).withOpacity(0.3),
                                            blurRadius: 12,
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          // file name text
                                          Text(
                                            docName,
                                            style: const TextStyle(
                                              color: Color(0xFF00ff41),
                                              fontSize: 16,
                                              letterSpacing: 1.2,
                                              fontFamily: 'monospace',
                                            ),
                                          ),

                                          // OPEN button
                                          ElevatedButton(
                                            onPressed: () {
                                              _openDocumentation(docName);
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(
                                                0xFF1a1f3a,
                                              ),
                                              foregroundColor: const Color(
                                                0xFF00d4ff,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 20,
                                                    vertical: 10,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                side: const BorderSide(
                                                  color: Color(0xFF00d4ff),
                                                  width: 1.5,
                                                ),
                                              ),
                                            ),
                                            child: const Text(
                                              "OPEN",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 1.2,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                        ),

                        const SizedBox(height: 50),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _traceforgemakedocs extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _MainAppBar(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF0a0e27),
              const Color(0xFF1a1f3a),
              const Color(0xFF0a0e27),
            ],
          ),
        ),
        child: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFF00ff41),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00ff41).withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: const Text(
                      "[ SECURE DOCUMENTATION SYSTEM ]",
                      style: TextStyle(
                        fontSize: 22,
                        color: Color(0xFF00ff41),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 50),
                  DropdownMenuExample(),
                  const SizedBox(height: 30),
                  const ButtonWidget(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ButtonWidget extends StatefulWidget {
  const ButtonWidget({super.key});

  @override
  State<ButtonWidget> createState() => _ButtonWidgetState();
}

class _ButtonWidgetState extends State<ButtonWidget> {
  String documentation = "";
  bool isLoading = false;
  String saveMessage = ""; // Add status message

  Future<void> fetchDocumentation() async {
    setState(() {
      isLoading = true;
      saveMessage = ""; // Clear previous messages
    });

    try {
      var response = await http.post(
        Uri.parse('http://localhost:8080/generateMarkDown/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'path': file_path}),
      );
      setState(() {
        documentation = response.body;
      });
    } catch (e) {
      setState(() {
        documentation = "Error: $e";
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/markdown.md');
  }

  Future<void> writeDocumentation() async {
    try {
      final file = await _localFile;
      await file.writeAsString(documentation);
      setState(() {
        saveMessage = "✓ Documentation saved successfully!";
        print(file.path);
      });
    } catch (e) {
      setState(() {
        saveMessage = "✗ Error saving file: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00ff41).withOpacity(0.5),
                  blurRadius: 15,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: ElevatedButton(
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all<Color>(
                  const Color(0xFF1a1f3a),
                ),
                foregroundColor: MaterialStateProperty.all<Color>(
                  const Color(0xFF00ff41),
                ),
                padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
                  const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: Color(0xFF00ff41), width: 2),
                  ),
                ),
              ),
              onPressed: fetchDocumentation,
              child: const Text(
                "⚡ GENERATE DOCUMENTATION",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (isLoading)
            Column(
              children: [
                const CircularProgressIndicator(color: Color(0xFF00ff41)),
                const SizedBox(height: 10),
                const Text(
                  "Processing...",
                  style: TextStyle(color: Color(0xFF00d4ff)),
                ),
              ],
            )
          else if (documentation.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(15),
              margin: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF1a1f3a),
                border: Border.all(color: const Color(0xFF00d4ff), width: 1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                documentation,
                style: const TextStyle(
                  color: Color(0xFFa0a0a0),
                  fontFamily: 'monospace',
                ),
              ),
            ),
          if (documentation.isNotEmpty) ...[
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00d4ff).withOpacity(0.5),
                    blurRadius: 15,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all<Color>(
                    const Color(0xFF1a1f3a),
                  ),
                  foregroundColor: MaterialStateProperty.all<Color>(
                    const Color(0xFF00d4ff),
                  ),
                  padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  ),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: const BorderSide(
                        color: Color(0xFF00d4ff),
                        width: 2,
                      ),
                    ),
                  ),
                ),
                onPressed: writeDocumentation, // Now properly async
                child: const Text(
                  "💾 SAVE DOCUMENTATION",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
          ],
          if (saveMessage.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              saveMessage,
              style: TextStyle(
                color: saveMessage.startsWith('✓')
                    ? const Color(0xFF00ff41)
                    : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class DropdownMenuExample extends StatefulWidget {
  const DropdownMenuExample({super.key});

  @override
  State<DropdownMenuExample> createState() => _DropdownMenuExampleState();
}

Future<List<String>> _returnmylist() async {
  final dir = Directory("/home/anishbellamkonda");
  List<String> files = [];
  var dirlist = dir.list(recursive: true);
  await for (var dire in dirlist) {
    if (dire.path.endsWith(".git")) {
      String parentpath = Directory(dire.path).parent.path;
      files.add(parentpath);
      if (files.length >= 15) break;
    }
  }
  return files;
}

typedef MenuEntry = DropdownMenuEntry<String>;

class _DropdownMenuExampleState extends State<DropdownMenuExample> {
  List<String> list = [];
  List<MenuEntry> menuEntries = [];
  String? dropdownValue;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    list = await _returnmylist();
    menuEntries = list
        .map((name) => MenuEntry(value: name, label: name))
        .toList();

    if (list.isNotEmpty) {
      setState(() {
        dropdownValue = list.first;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (list.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF00ff41)),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF1a1f3a),
        border: Border.all(color: const Color(0xFF00d4ff), width: 2),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00d4ff).withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.folder_open, color: Color(0xFF00d4ff), size: 20),
          const SizedBox(width: 10),
          DropdownMenu<String>(
            initialSelection: dropdownValue,
            onSelected: (String? value) {
              setState(() {
                dropdownValue = value!;
                file_path = value;
              });
            },
            dropdownMenuEntries: menuEntries,
            textStyle: const TextStyle(
              color: Color(0xFF00ff41),
              fontFamily: 'monospace',
            ),
            inputDecorationTheme: const InputDecorationTheme(
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}
