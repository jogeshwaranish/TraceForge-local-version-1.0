import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../services/repo_discovery_service.dart';
import '../services/traceforge_api.dart';
import '../widgets/traceforge_scaffold.dart';

class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({super.key});

  static const routeName = '/generate';

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  final _api = TraceForgeApi();
  final _repoService = RepoDiscoveryService();

  late final TextEditingController _rootController;
  Future<List<String>>? _repoFuture;

  String? _selectedRepo;
  String _documentation = '';
  bool _isGenerating = false;
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    _rootController = TextEditingController(text: _repoService.defaultRoot);
    _discoverRepos();
  }

  @override
  void dispose() {
    _api.dispose();
    _rootController.dispose();
    super.dispose();
  }

  void _discoverRepos() {
    final future = _repoService.discoverGitRepos(
      root: _rootController.text.trim().isEmpty
          ? _repoService.defaultRoot
          : _rootController.text.trim(),
      limit: 20,
    );
    setState(() {
      _repoFuture = future;
    });
    future.then((repos) {
      if (!mounted || repos.isEmpty) return;
      if (_selectedRepo == null || !repos.contains(_selectedRepo)) {
        setState(() => _selectedRepo = repos.first);
      }
    });
  }

  Future<void> _generateDocumentation() async {
    if (_selectedRepo == null) return;
    setState(() {
      _isGenerating = true;
      _statusMessage = '';
      _documentation = '';
    });
    try {
      final docs = await _api.generateDocumentation(_selectedRepo!);
      setState(() {
        _documentation = docs;
      });
    } catch (err) {
      setState(() {
        _statusMessage = '✗ Error generating documentation: $err';
      });
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  Future<void> _saveDocumentation() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/markdown.md');
      await file.writeAsString(_documentation);
      setState(() {
        _statusMessage = '✓ Documentation saved to ${file.path}';
      });
    } catch (err) {
      setState(() {
        _statusMessage = '✗ Error saving file: $err';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return TraceForgeScaffold(
      currentRouteName: GeneratorScreen.routeName,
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
                      '[ SECURE DOCUMENTATION SYSTEM ]',
                      style: TextStyle(
                        fontSize: 22,
                        color: Color(0xFF00ff41),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildRootSelector(),
                  const SizedBox(height: 20),
                  _buildRepoDropdown(),
                  const SizedBox(height: 30),
                  _buildGenerateButton(),
                  const SizedBox(height: 20),
                  if (_isGenerating) _buildLoading(),
                  if (!_isGenerating && _documentation.isNotEmpty)
                    _buildDocumentationPreview(),
                  if (_documentation.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _buildSaveButton(),
                  ],
                  if (_statusMessage.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      _statusMessage,
                      style: TextStyle(
                        color: _statusMessage.startsWith('✓')
                            ? const Color(0xFF00ff41)
                            : Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRootSelector() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _rootController,
            style: const TextStyle(color: Color(0xFF00ff41)),
            decoration: const InputDecoration(
              labelText: 'Repository root directory',
              labelStyle: TextStyle(color: Color(0xFFa0a0a0)),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF00d4ff)),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF00ff41)),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        ElevatedButton(
          onPressed: _discoverRepos,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1a1f3a),
            foregroundColor: const Color(0xFF00ff41),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: Color(0xFF00ff41)),
            ),
          ),
          child: const Text(
            'SCAN',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
        ),
      ],
    );
  }

  Widget _buildRepoDropdown() {
    return FutureBuilder<List<String>>(
      future: _repoFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF00ff41)),
          );
        }
        if (snapshot.hasError) {
          return Text(
            'Error scanning repos: ${snapshot.error}',
            style: const TextStyle(color: Colors.redAccent),
          );
        }
        final repos = snapshot.data ?? [];
        if (repos.isEmpty) {
          return const Text(
            'No repositories found. Adjust the root directory and scan again.',
            style: TextStyle(color: Color(0xFFa0a0a0)),
          );
        }
        _selectedRepo ??= repos.first;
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
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedRepo,
              isExpanded: true,
              dropdownColor: const Color(0xFF1a1f3a),
              style: const TextStyle(
                color: Color(0xFF00ff41),
                fontFamily: 'monospace',
              ),
              items: repos
                  .map(
                    (path) => DropdownMenuItem(
                      value: path,
                      child: Text(path, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedRepo = value;
                });
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildGenerateButton() {
    return ElevatedButton(
      onPressed: _selectedRepo == null || _isGenerating
          ? null
          : _generateDocumentation,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF1a1f3a),
        foregroundColor: const Color(0xFF00ff41),
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Color(0xFF00ff41), width: 2),
        ),
      ),
      child: const Text(
        '⚡ GENERATE DOCUMENTATION',
        style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildLoading() {
    return Column(
      children: const [
        CircularProgressIndicator(color: Color(0xFF00ff41)),
        SizedBox(height: 10),
        Text('Processing...', style: TextStyle(color: Color(0xFF00d4ff))),
      ],
    );
  }

  Widget _buildDocumentationPreview() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1a1f3a),
        border: Border.all(color: const Color(0xFF00d4ff), width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _documentation,
        style: const TextStyle(
          color: Color(0xFFa0a0a0),
          fontFamily: 'monospace',
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: _saveDocumentation,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF1a1f3a),
        foregroundColor: const Color(0xFF00d4ff),
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Color(0xFF00d4ff), width: 2),
        ),
      ),
      child: const Text(
        '💾 SAVE DOCUMENTATION',
        style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
      ),
    );
  }
}
