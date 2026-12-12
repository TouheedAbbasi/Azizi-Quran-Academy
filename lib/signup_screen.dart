import 'package:flutter/material.dart';
import 'l10n.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme.dart';

/// Student self-registration. The account is created as a pending student;
/// the admin must approve it before it can log in.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  bool _done = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final email = _email.text.trim();
    final password = _password.text;
    if (name.isEmpty || email.isEmpty) {
      setState(() => _error = context.tr('su.err_name'));
      return;
    }
    if (password.length < 8) {
      setState(() => _error = context.tr('su.err_len'));
      return;
    }
    if (password != _confirm.text) {
      setState(() => _error = context.tr('su.err_match'));
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await Supabase.instance.client.auth
          .signUp(email: email, password: password, data: {'full_name': name});
      if (!mounted) return;
      if (res.session != null) {
        // Signed in straight away: close this page, the app opens the student dashboard.
        Navigator.of(context).popUntil((r) => r.isFirst);
        return;
      }
      setState(() => _done = true);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = context.tr('login.err_net'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('su.title')), actions: const [LangMenuButton()]),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: _done ? _success(context) : _form(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _success(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.check_circle_outline, size: 72, color: AqaColors.green),
        const SizedBox(height: 16),
        Text(
          context.tr('su.done_t'),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          context.tr('su.done_b2'),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.tr('su.back')),
        ),
      ],
    );
  }

  Widget _form(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
              labelText: context.tr('f.name'), prefixIcon: const Icon(Icons.person_outline)),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
              labelText: context.tr('login.email'), prefixIcon: const Icon(Icons.email_outlined)),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _password,
          obscureText: true,
          decoration: InputDecoration(
              labelText: context.tr('su.pw'),
              prefixIcon: const Icon(Icons.lock_outline)),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _confirm,
          obscureText: true,
          decoration: InputDecoration(
              labelText: context.tr('su.confirm'),
              prefixIcon: const Icon(Icons.lock_outline)),
        ),
        if (_error != null) ...[
          const SizedBox(height: 14),
          Text(_error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
        const SizedBox(height: 22),
        FilledButton(
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: AqaColors.cream))
              : Text(context.tr('su.btn')),
        ),
      ],
    );
  }
}
