import 'package:flutter/material.dart';

import '../models/repo_document.dart';
import '../screens/doc_view_screen.dart';
import '../services/traceforge_api.dart';
import '../widgets/traceforge_scaffold.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _api = TraceForgeApi();
  Future<List<RepoDocument>>? _docsFuture;

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }

  void _fetchDocs() {
    setState(() {
      _docsFuture = _api.fetchAvailableDocs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return TraceForgeScaffold(
      currentRouteName: HomeScreen.routeName,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0a0e27), Color(0xFF1a1f3a), Color(0xFF0a0e27)],
          ),
        ),
        child: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: _fetchDocs,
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
                  _docsFuture == null
                      ? _buildPlaceholder()
                      : FutureBuilder<List<RepoDocument>>(
                          future: _docsFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return _buildLoading();
                            }
                            if (snapshot.hasError) {
                              return _buildError(snapshot.error.toString());
                            }
                            final docs = snapshot.data ?? [];
                            if (docs.isEmpty) {
                              return _buildEmpty();
                            }
                            return _buildList(docs);
                          },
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

  Widget _buildPlaceholder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _containerDecoration(),
      child: const Text(
        'Press "Fetch Documentation Files" to retrieve the latest docs.',
        style: TextStyle(color: Color(0xFFa0a0a0), fontSize: 16),
      ),
    );
  }

  Widget _buildLoading() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: _containerDecoration(),
      child: const Center(
        child: CircularProgressIndicator(color: Color(0xFF00ff41)),
      ),
    );
  }

  Widget _buildError(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _containerDecoration(),
      child: Text(
        'Error: $message',
        style: const TextStyle(color: Colors.redAccent, fontSize: 16),
      ),
    );
  }

  Widget _buildEmpty() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _containerDecoration(),
      child: const Text(
        'No documentation files found.',
        style: TextStyle(color: Color(0xFFa0a0a0), fontSize: 16),
      ),
    );
  }

  Widget _buildList(List<RepoDocument> docs) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _containerDecoration(),
      child: Column(
        children: docs
            .map(
              (doc) => Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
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
                      color: const Color(0xFF00ff41).withOpacity(0.3),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        doc.repoName,
                        style: const TextStyle(
                          color: Color(0xFF00ff41),
                          fontSize: 16,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pushNamed(
                          DocViewScreen.routeName,
                          arguments: DocViewArgs(doc.id, doc.repoName),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1a1f3a),
                        foregroundColor: const Color(0xFF00d4ff),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: const BorderSide(
                            color: Color(0xFF00d4ff),
                            width: 1.5,
                          ),
                        ),
                      ),
                      child: const Text(
                        'OPEN',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  BoxDecoration _containerDecoration() {
    return BoxDecoration(
      color: const Color(0xFF1a1f3a),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFF00d4ff), width: 2),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF00d4ff).withOpacity(0.4),
          blurRadius: 25,
          spreadRadius: 1,
        ),
      ],
    );
  }
}
