import 'package:flutter/material.dart';

class TraceForgeScaffold extends StatelessWidget {
  const TraceForgeScaffold({
    super.key,
    required this.body,
    this.currentRouteName,
  });

  final Widget body;
  final String? currentRouteName;

  static const _homeRoute = '/';
  static const _generatorRoute = '/generate';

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
              'TraceForge',
              style: TextStyle(
                color: Color(0xFF00ff41),
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => _navigateIfNeeded(context, _homeRoute),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF00ff41),
              ),
              child: const Text(
                'Home',
                style: TextStyle(
                  color: Color(0xFF00ff41),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(width: 16),
            TextButton(
              onPressed: () => _navigateIfNeeded(context, _generatorRoute),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF00ff41),
              ),
              child: const Text(
                'Make Documentation',
                style: TextStyle(
                  color: Color(0xFF00ff41),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
        actions: const [
          Icon(Icons.settings, color: Color(0xFF00d4ff)),
          SizedBox(width: 8),
          Icon(Icons.account_circle, color: Color(0xFF00d4ff)),
          SizedBox(width: 16),
        ],
      ),
      body: body,
    );
  }

  void _navigateIfNeeded(BuildContext context, String routeName) {
    if (currentRouteName == routeName) {
      return;
    }
    if (routeName == _homeRoute) {
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(routeName, (route) => false);
    } else {
      Navigator.of(context).pushNamed(routeName);
    }
  }
}
