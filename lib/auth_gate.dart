import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'home_screens.dart';
import 'public_shell.dart';
import 'push.dart';
import 'roles.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;
    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (context, _) {
        final session = auth.currentSession;
        if (session == null) return const PublicShell();
        return ProfileLoader(key: ValueKey(session.user.id));
      },
    );
  }
}

class ProfileLoader extends StatefulWidget {
  const ProfileLoader({super.key});

  @override
  State<ProfileLoader> createState() => _ProfileLoaderState();
}

class _ProfileLoaderState extends State<ProfileLoader> {
  late Future<Map<String, dynamic>?> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Map<String, dynamic>?> _load() async {
    final client = Supabase.instance.client;
    final uid = client.auth.currentUser!.id;
    final row =
        await client.from('profiles').select().eq('id', uid).maybeSingle();
    final expected = expectedRole.value;
    expectedRole.value = null;

    if (row == null) return null;

    if (row['approval'] == 'pending') {
      loginError.value =
          'Your registration is waiting for admin approval. Please try again later.';
      await client.auth.signOut();
      return null;
    }
    if (row['approval'] == 'rejected') {
      loginError.value = 'Your registration was not approved. Contact the academy.';
      await client.auth.signOut();
      return null;
    }

    if (row['is_active'] == false) {
      loginError.value = 'This account has been deactivated. Contact the admin.';
      await client.auth.signOut();
      return null;
    }

    final role = roleFromString(row['role'] as String?);
    if (expected != null && role != expected && !(role == AppRole.admin && expected == AppRole.teacher)) {
      loginError.value =
          'This account is not a ${roleLabel(expected)} account. Choose the correct login type.';
      await client.auth.signOut();
      return null;
    }
    Push.registerForUser();
    return row;
  }

  void _retry() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snap.hasError) {
          return _Message(
            text: 'Could not load your profile. Check your internet connection.',
            onRetry: _retry,
          );
        }
        final row = snap.data;
        if (row == null) {
          // Either signed out (role/active check) or no profile row exists.
          if (Supabase.instance.client.auth.currentSession == null) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return const _Message(
            text: 'No profile found for this account. Contact the admin.',
          );
        }
        final role = roleFromString(row['role'] as String?) ?? AppRole.student;
        return DashboardScreen(
          name: (row['full_name'] as String?)?.trim().isNotEmpty == true
              ? row['full_name'] as String
              : (Supabase.instance.client.auth.currentUser?.email ?? ''),
          role: role,
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              if (onRetry != null)
                FilledButton(onPressed: onRetry, child: const Text('Retry')),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Supabase.instance.client.auth.signOut(),
                child: const Text('Log out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
