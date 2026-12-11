import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_gate.dart';
import 'public_shell.dart';
import 'theme.dart';

// Injected at build time: --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final configured = supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  if (configured) {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }
  runApp(AqaApp(configured: configured));
}

class AqaApp extends StatelessWidget {
  const AqaApp({super.key, required this.configured});
  final bool configured;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Azizi Quran Academy',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: configured ? const AuthGate() : const PublicShell(loginEnabled: false),
    );
  }
}

class ConfigMissingScreen extends StatelessWidget {
  const ConfigMissingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'App is not configured.\nSUPABASE_URL and SUPABASE_ANON_KEY are missing from the build.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
