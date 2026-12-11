import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme.dart';

/// Admin: approve or reject new accounts.
class ApprovalsScreen extends StatefulWidget {
  const ApprovalsScreen({super.key});

  @override
  State<ApprovalsScreen> createState() => _ApprovalsScreenState();
}

class _ApprovalsScreenState extends State<ApprovalsScreen> {
  final _c = Supabase.instance.client;
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _pending = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _c
          .from('profiles')
          .select()
          .eq('approval', 'pending')
          .order('created_at');
      if (!mounted) return;
      setState(() {
        _pending = List<Map<String, dynamic>>.from(data);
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

  Future<void> _decide(Map<String, dynamic> p, {required bool approve, String role = 'student'}) async {
    try {
      await _c.from('profiles').update(approve
          ? {'approval': 'approved', 'is_active': true, 'role': role}
          : {'approval': 'rejected', 'is_active': false}).eq('id', p['id']);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pending Approvals'), actions: [
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
      ]),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
              : _pending.isEmpty
                  ? const Center(child: Text('No pending registrations.'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _pending.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final p = _pending[i];
                        final name = (p['full_name'] ?? '').toString();
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name.isEmpty ? '(no name)' : name,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                                Text((p['email'] ?? '').toString()),
                                const SizedBox(height: 10),
                                Wrap(spacing: 8, runSpacing: 6, children: [
                                  FilledButton(
                                    style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                                    onPressed: () => _decide(p, approve: true),
                                    child: const Text('Approve as Student'),
                                  ),
                                  OutlinedButton(
                                    onPressed: () => _decide(p, approve: true, role: 'teacher'),
                                    child: const Text('Approve as Teacher'),
                                  ),
                                  TextButton(
                                    onPressed: () => _decide(p, approve: false),
                                    child: Text('Reject', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                                  ),
                                ]),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
