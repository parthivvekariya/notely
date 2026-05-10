import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'providers/auth_provider.dart';
import 'providers/notes_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/notes/notes_list_screen.dart';
import 'screens/notes/note_editor_screen.dart';
import 'models/note.dart';
import 'utils/app_theme.dart';
import 'utils/constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    anonKey: AppConstants.supabaseAnonKey,
    // Session persistence is enabled by default via flutter_secure_storage.
  );

  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(),
        ),
        // NotesProvider receives the current user ID whenever auth changes.
        ChangeNotifierProxyProvider<AuthProvider, NotesProvider>(
          create: (_) => NotesProvider(),
          update: (_, auth, notes) {
            notes!.updateUser(auth.user?.id);
            return notes;
          },
        ),
      ],
      child: MaterialApp(
        title: 'Notes',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case LoginScreen.route:
              return _fade(const LoginScreen());
            case SignupScreen.route:
              return _fade(const SignupScreen());
            case NotesListScreen.route:
              return _fade(const NotesListScreen());
            case NoteEditorScreen.route:
              return MaterialPageRoute(
                builder: (_) =>
                    NoteEditorScreen(note: settings.arguments as Note?),
              );
            default:
              return _fade(const SplashScreen());
          }
        },
      ),
    );
  }

  PageRouteBuilder _fade(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
      transitionDuration: const Duration(milliseconds: 250),
    );
  }
}
