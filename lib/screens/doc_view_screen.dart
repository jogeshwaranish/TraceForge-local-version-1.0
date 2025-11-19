import 'package:flutter/material.dart';

import '../services/traceforge_api.dart';
import '../widgets/traceforge_scaffold.dart';

class DocViewArgs {
  const DocViewArgs(this.id, this.repoName);

  final int id;
  final String repoName;
}

class DocViewScreen extends StatefulWidget {
  const DocViewScreen({super.key, required this.args});

  final DocViewArgs args;

  static const routeName = '/docs';

  @override
  State<DocViewScreen> createState() => _DocViewScreenState();
}

class _DocViewScreenState extends State<DocViewScreen> {
  final _api = TraceForgeApi();
  late Future<String> _docFuture;

  @override
  void initState() {
    super.initState();
    _docFuture = _api.fetchDocumentationBody(widget.args.id);
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TraceForgeScaffold(
      currentRouteName: DocViewScreen.routeName,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: FutureBuilder<String>(
          future: _docFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF00ff41)),
              );
            }
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error fetching documentation.\n${snapshot.error}',
                  style: const TextStyle(color: Colors.redAccent),
                  textAlign: TextAlign.center,
                ),
              );
            }
            final documentation = snapshot.data ?? '';
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.args.repoName,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00ff41),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(
                      documentation,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        color: Color(0xFFa0a0a0),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
