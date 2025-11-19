import 'dart:io';

class RepoDiscoveryService {
  RepoDiscoveryService({String? defaultRoot, this.maxDepth = 4})
    : _defaultRoot = defaultRoot ?? _resolveDefaultRoot();

  final int maxDepth;
  final String _defaultRoot;

  String get defaultRoot => _defaultRoot;

  static String _resolveDefaultRoot() {
    final envHome = Platform.environment['HOME'];
    if (envHome != null && envHome.isNotEmpty) {
      return envHome;
    }
    return Directory.current.path;
  }

  Future<List<String>> discoverGitRepos({String? root, int limit = 25}) async {
    final rootDirectory = Directory(root ?? _defaultRoot);
    if (!await rootDirectory.exists()) {
      throw FileSystemException('Directory does not exist', rootDirectory.path);
    }

    final repos = <String>[];
    final queue = <_DirectoryDepth>[_DirectoryDepth(rootDirectory, 0)];

    while (queue.isNotEmpty && repos.length < limit) {
      final current = queue.removeAt(0);

      if (!_canAccessDirectory(current.directory)) {
        continue;
      }

      await for (final entity in current.directory.list(followLinks: false)) {
        if (entity is Directory) {
          final name = entity.path.split(Platform.pathSeparator).last;
          if (name == '.git') {
            final repoPath = entity.parent.path;
            if (!repos.contains(repoPath)) {
              repos.add(repoPath);
            }
            if (repos.length >= limit) break;
          } else if (current.depth < maxDepth) {
            queue.add(_DirectoryDepth(entity, current.depth + 1));
          }
        }
      }
    }

    return repos;
  }

  bool _canAccessDirectory(Directory directory) {
    try {
      directory.statSync();
      directory.listSync(recursive: false);
      return true;
    } on FileSystemException {
      return false;
    }
  }
}

class _DirectoryDepth {
  _DirectoryDepth(this.directory, this.depth);

  final Directory directory;
  final int depth;
}
