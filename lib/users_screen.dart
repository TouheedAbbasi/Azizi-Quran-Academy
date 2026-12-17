import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'ui_kit.dart';

/// Admin: all accounts. Promote a student to teacher, reset a password, deactivate.
/// (Admin accounts can only be created with SQL, for safety.)
class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _c = Supabase.instance.client;
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _rows = [];
  int _filter = 0;
  String _q = '';
  static const _roles = ['all', 'student', 'teacher', 'admin'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _msg(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _c
          .from('profiles')
          .select('id, full_name, email, role, is_active, created_at')
          .order('created_at', ascending: false)
          .limit(500);
      if (!mounted) return;
      setState(() {
        _rows = List<Map<String, dynamic>>.from(data as List);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _update(Map<String, dynamic> u, Map<String, dynamic> change) async {
    try {
      await _c.from('profiles').update(change).eq('id', u['id']);
      await _load();
    } catch (e) {
      _msg('Failed: $e');
    }
  }

  Future<void> _setPassword(Map<String, dynamic> u) async {
    final ctl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('New password for ${(u['full_name'] ?? u['email'] ?? '').toString()}'),
        content: TextField(controller: ctl, decoration: const InputDecoration(labelText: 'New password (min 8 characters)')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Set password')),
        ],
      ),
    );
    final pw = ctl.text;
    ctl.dispose();
    if (ok != true) return;
    if (pw.length < 8) {
      _msg('Password must be at least 8 characters.');
      return;
    }
    try {
      await _c.rpc('admin_set_password', params: {'p_user': u['id'], 'p_password': pw});
      _msg('Password changed. Tell the user the new password.');
    } catch (e) {
      _msg('Failed: $e');
    }
  }

  Future<void> _sheet(Map<String, dynamic> u) async {
    final isActive = u['is_active'] == true;
    final role = u['role'];
    final a = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: Avatar((u['full_name'] ?? u['email'] ?? '').toString()),
            title: Text((u['full_name'] ?? '').toString().isEmpty ? (u['email'] ?? '').toString() : (u['full_name']).toString(),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${u['email']}'),
          ),
          const Divider(),
          if (role == 'student')
            ListTile(leading: const Icon(Icons.badge_outlined), title: const Text('Make teacher'), onTap: () => Navigator.pop(ctx, 'teacher')),
          if (role == 'teacher')
            ListTile(leading: const Icon(Icons.school_outlined), title: const Text('Make student'), onTap: () => Navigator.pop(ctx, 'student')),
          ListTile(leading: const Icon(Icons.key_outlined), title: const Text('Set a new password'), onTap: () => Navigator.pop(ctx, 'password')),
          ListTile(
            leading: Icon(isActive ? Icons.block : Icons.check_circle_outline),
            title: Text(isActive ? 'Deactivate account' : 'Activate account'),
            onTap: () => Navigator.pop(ctx, 'toggle'),
          ),
        ]),
      ),
    );
    if (a == null) return;
    if (a == 'password') {
      _setPassword(u);
    } else if (a == 'toggle') {
      _update(u, {'is_active': !isActive});
    } else {
      _update(u, {'role': a});
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = _c.auth.currentUser?.id;
    int count(String r) => r == 'all' ? _rows.length : _rows.where((u) => u['role'] == r).length;
    final labels = [for (final r in _roles) '${r[0].toUpperCase()}${r.substring(1)} (${count(r)})'];
    final list = _rows.where((u) {
      if (_filter != 0 && u['role'] != _roles[_filter]) return false;
      if (_q.isEmpty) return true;
      return '${u['full_name']} ${u['email']}'.toLowerCase().contains(_q.toLowerCase());
    }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Users'), actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 8), child: SearchField(hint: 'Search name or email', onChanged: (v) => setState(() => _q = v.trim()))),
        FilterRow(labels: labels, selected: _filter, onChanged: (i) => setState(() => _filter = i)),
        const SizedBox(height: 8),
        Expanded(
          child: StateBody(
            loading: _loading,
            error: _error,
            isEmpty: list.isEmpty,
            emptyText: 'No users found.',
            emptyIcon: Icons.people_outline,
            onRetry: _load,
            child: RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final u = list[i];
                  final role = (u['role'] ?? '').toString();
                  final locked = role == 'admin' || u['id'] == me;
                  final name = (u['full_name'] ?? '').toString();
                  return ItemCard(
                    index: i,
                    leading: Avatar(name.isEmpty ? (u['email'] ?? '').toString() : name,
                        tone: role == 'admin' ? Tone.gold : (role == 'teacher' ? Tone.green : Tone.grey)),
                    title: name.isEmpty ? (u['email'] ?? '').toString() : name,
                    subtitle: name.isEmpty ? null : (u['email'] ?? '').toString(),
                    badges: [
                      Pill(role, tone: role == 'admin' ? Tone.gold : (role == 'teacher' ? Tone.green : Tone.grey)),
                      if (u['is_active'] != true) const Pill('Deactivated', tone: Tone.red),
                    ],
                    trailing: Icon(locked ? Icons.lock_outline : Icons.chevron_right, size: 20),
                    onTap: locked ? null : () => _sheet(u),
                  );
                },
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
