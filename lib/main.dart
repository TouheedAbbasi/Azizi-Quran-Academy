import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_gate.dart';
import 'l10n.dart';
import 'public_shell.dart';
import 'push.dart';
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
  await Push.init();
  runApp(AqaApp(configured: configured));
}

class AqaApp extends StatefulWidget {
  const AqaApp({super.key, required this.configured});
  final bool configured;

  @override
  State<AqaApp> createState() => _AqaAppState();
}

class _AqaAppState extends State<AqaApp> {
  final _lang = LangController();

  @override
  void initState() {
    super.initState();
    _lang.load();
  }

  @override
  void dispose() {
    _lang.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LangScope(
      controller: _lang,
      child: ListenableBuilder(
        listenable: _lang,
        builder: (context, _) => MaterialApp(
        title: 'Azizi Quran Academy',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(_lang.lang),
        builder: (context, child) => Directionality(
          textDirection: context.lang == Lang.ur ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
        home: widget.configured ? const AuthGate() : const PublicShell(loginEnabled: false),
      ),
      ),
    );
  }
}
