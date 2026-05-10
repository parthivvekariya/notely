import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'auth/login_screen.dart';
import 'notes/notes_list_screen.dart';

/// Shown briefly on startup while we resolve the persisted auth session.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Wait one frame so the provider tree is fully built before navigating.
    WidgetsBinding.instance.addPostFrameCallback((_) => _redirect());
  }

  void _redirect() {
    final auth = context.read<AuthProvider>();

    // AuthStatus.unknown means we're still waiting for the stream — listen.
    if (auth.status == AuthStatus.unknown) {
      auth.addListener(_onAuthChanged);
    } else {
      _navigate(auth.status);
    }
  }

  void _onAuthChanged() {
    final auth = context.read<AuthProvider>();
    if (auth.status != AuthStatus.unknown) {
      auth.removeListener(_onAuthChanged);
      _navigate(auth.status);
    }
  }

  void _navigate(AuthStatus status) {
    if (!mounted) return;
    final route = status == AuthStatus.authenticated
        ? NotesListScreen.route
        : LoginScreen.route;
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sticky_note_2_rounded, size: 72, color: color),
            const SizedBox(height: 24),
            CircularProgressIndicator(color: color),
          ],
        ),
      ),
    );
  }
}
