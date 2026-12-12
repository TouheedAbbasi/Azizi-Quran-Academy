import 'package:flutter/material.dart';
import 'l10n.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'certificates_screen.dart';
import 'roles.dart';
import 'signup_screen.dart';
import 'theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.initialRole = AppRole.student, this.staff = false});
  final AppRole initialRole;
  final bool staff;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  late AppRole _role;
  bool _loading = false;
  bool _hidePassword = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _role = widget.staff
        ? (widget.initialRole == AppRole.student ? AppRole.teacher : widget.initialRole)
        : AppRole.student;
    _error = loginError.value;
    loginError.value = null;
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = context.tr('login.err_empty'));
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    expectedRole.value = _role;
    try {
      await Supabase.instance.client.auth
          .signInWithPassword(email: email, password: password);
      // AuthGate shows the dashboard; close the login page.
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } on AuthException catch (e) {
      expectedRole.value = null;
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      expectedRole.value = null;
      if (!mounted) return;
      setState(() => _error = context.tr('login.err_net'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('login.title')),
        actions: const [LangMenuButton()],
        backgroundColor: AqaColors.cream,
        foregroundColor: AqaColors.green,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  Image.asset('assets/logo.png', height: 190),
                  const SizedBox(height: 20),
                  if (widget.staff)
                  SegmentedButton<AppRole>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: AppRole.teacher, label: Text(context.tr('role.teacher'))),
                      ButtonSegment(value: AppRole.admin, label: Text(context.tr('role.admin'))),
                    ],
                    selected: {_role},
                    onSelectionChanged: (s) => setState(() => _role = s.first),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: InputDecoration(
                      labelText: context.tr('login.email'),
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _password,
                    obscureText: _hidePassword,
                    autofillHints: const [AutofillHints.password],
                    onSubmitted: (_) => _login(),
                    decoration: InputDecoration(
                      labelText: context.tr('login.password'),
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(_hidePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined),
                        onPressed: () =>
                            setState(() => _hidePassword = !_hidePassword),
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: _loading ? null : _login,
                    child: _loading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.5, color: AqaColors.cream),
                          )
                        : Text(context.tr('login.btn')),
                  ),
                  const SizedBox(height: 8),
                  if (_role == AppRole.student)
                    TextButton(
                      onPressed: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const SignupScreen())),
                      child: Text(context.tr('more.register')),
                    ),
                  TextButton(
                    onPressed: () => showVerifyDialog(context),
                    child: Text(context.tr('more.verify')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
