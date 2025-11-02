import 'package:flutter/material.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

Future<void> main() async {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
      ),
      home: _traceforgehome(),
    );
  }
}

String createDocumentation() {
  var request = http.get(Uri.parse('http://localhost:8080/getMarkDown/'));
  return request.toString();
}

class _traceforgehome extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text("TraceForge"),
        actions: <Widget>[
          IconButton(icon: const Icon(Icons.settings), onPressed: () {}),
          IconButton(onPressed: () {}, icon: const Icon(Icons.account_circle)),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Welcome to TraceForge!", style: TextStyle(fontSize: 20)),
              DropdownMenuExample(),
              const ButtonWidget(),
            ],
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

  Future<void> fetchDocumentation() async {
    setState(() {
      isLoading = true;
    });

    try {
      var response = await http.get(
        Uri.parse('http://localhost:8080/getMarkDown/'),
      );
      setState(() {
        documentation = response.body;
      });
    } catch (e) {
      setState(() {
        documentation = "Error";
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          ElevatedButton(
            style: ButtonStyle(
              foregroundColor: MaterialStateProperty.all<Color>(Colors.green),
            ),
            onPressed: fetchDocumentation,
            child: const Text("Make Documenation"),
          ),
          if (isLoading)
            const CircularProgressIndicator()
          else
            Text(documentation),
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
      files.add(dire.path);
      if (files.length >= 15) break; // Stop after 15 entries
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
      return Center(child: CircularProgressIndicator());
    }

    return DropdownMenu<String>(
      initialSelection: dropdownValue,
      onSelected: (String? value) {
        setState(() {
          dropdownValue = value!;
        });
      },
      dropdownMenuEntries: menuEntries,
    );
  }
}
