import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme.dart';

/// Admin: see all accounts, promote a student to teacher, deactivate accounts.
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
  String _filter = 'all';
  String _q = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _msg(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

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
        content: TextField(
          controller: ctl,
          decoration: const InputDecoration(labelText: 'New password (min 8 characters)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Set password')),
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

  Future<void> _roleDialog(Map<String, dynamic> u) async {
    final r = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text((u['full_name'] ?? u['email'] ?? '').toString()),
        children: [
          SimpleDialogOption(onPressed: () => Navigator.pop(ctx, 'student'), child: const Text('Make Student')),
          SimpleDialogOption(onPressed: () => Navigator.pop(ctx, 'teacher'), child: const Text('Make Teacher')),
          SimpleDialogOption(onPressed: () => Navigator.pop(ctx, 'password'), child: const Text('Set a new password')),
        ],
      ),
    );
    if (r == 'password') {
      _setPassword(u);
      return;
    }
    if (r != null && r != u['role']) _update(u, {'role': r});
  }

  @override
  Widget build(BuildContext context) {
    final me = _c.auth.currentUser?.id;
    final list = _rows.where((u) {
      if (_filter != 'all' && u['role'] != _filter) return false;
      if (_q.isEmpty) return true;
      final hay = '${u['full_name']} ${u['email']}'.toLowerCase();
      return hay.contains(_q.toLowerCase());
    }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Users'), actions: [
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
      ]),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              onChanged: (v) => setState(() => _q = v.trim()),
              decoration: const InputDecoration(hintText: 'Search name or email', prefixIcon: Icon(Icons.search)),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              for (final f in const ['all', 'student', 'teacher', 'admin'])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(f[0].toUpperCase() + f.substring(1)),
                    selected: _filter == f,
                    selectedColor: AqaColors.gold.withValues(alpha: 0.35),
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
            ]),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
                    : list.isEmpty
                        ? const Center(child: Text('No users.'))
                        : ListView.separated(
                            padding: const EdgeInsets.all(12),
                            itemCount: list.length,
                            separatorBuilder: (_, __) => const Divider(height: 1),
                            itemBuilder: (context, i) {
                              final u = list[i];
                              final isAdmin = u['role'] == 'admin';
                              final isMe = u['id'] == me;
                              final name = (u['full_name'] ?? '').toString();
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isAdmin ? AqaColors.gold : AqaColors.green,
                                  child: Icon(isAdmin ? Icons.admin_panel_settings : (u['role'] == 'teacher' ? Icons.person : Icons.school),
                                      color: Colors.white, size: 20),
                                ),
                                title: Text(name.isEmpty ? (u['email'] ?? '').toString() : name,
                                    style: const TextStyle(fontWeight: FontWeight.w700)),
                                subtitle: Text('${u['email']} · ${u['role']}'),
                                trailing: (isAdmin || isMe)
                                    ? const Icon(Icons.lock_outline)
                                    : Switch(
                                        value: u['is_active'] == true,
                                        onChanged: (v) => _update(u, {'is_active': v}),
                                      ),
                                onTap: (isAdmin || isMe) ? null : () => _roleDialog(u),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
