import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'roles.dart';
import 'theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, required this.role});
  final AppRole role;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _c = Supabase.instance.client;
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _items = [];

  bool get _isAdmin => widget.role == AppRole.admin;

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
          .from('notifications')
          .select()
          .order('created_at', ascending: false);
      if (!mounted) return;
      setState(() {
        _items = List<Map<String, dynamic>>.from(data);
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

  String _when(dynamic v) {
    final d = DateTime.tryParse((v ?? '').toString())?.toLocal();
    if (d == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }

  Future<void> _create() async {
    final title = TextEditingController();
    final body = TextEditingController();
    String audience = 'all';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('New notification'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
              const SizedBox(height: 10),
              TextField(
                  controller: body,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Message')),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: audience,
                decoration: const InputDecoration(labelText: 'Send to'),
                items: const [
                  DropdownMenuItem(value: 'all', child: Text('Everyone')),
                  DropdownMenuItem(value: 'students', child: Text('Students')),
                  DropdownMenuItem(value: 'teachers', child: Text('Teachers')),
                ],
                onChanged: (v) => setD(() => audience = v ?? 'all'),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Send')),
          ],
        ),
      ),
    );
    final t = title.text.trim();
    final b = body.text.trim();
    title.dispose();
    body.dispose();
    if (ok != true || t.isEmpty) return;
    try {
      await _c.from('notifications').insert({'title': t, 'body': b, 'audience': audience});
      var pushMsg = '';
      try {
        final r = await _c.functions.invoke('send-push', body: {'title': t, 'body': b, 'audience': audience});
        final d = r.data;
        pushMsg = d is Map ? 'Push sent to ${d['sent']} device(s)' : '';
      } catch (_) {
        pushMsg = 'Saved. Push alert not sent (send-push function is not set up yet).';
      }
      await _load();
      if (mounted && pushMsg.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pushMsg)));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  Future<void> _delete(Map<String, dynamic> n) async {
    try {
      await _c.from('notifications').delete().eq('id', n['id']);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications'), actions: [
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
      ]),
      floatingActionButton: _isAdmin
          ? FloatingActionButton.extended(
              onPressed: _create, icon: const Icon(Icons.add), label: const Text('New'))
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
              : _items.isEmpty
                  ? const Center(child: Text('No notifications yet.'))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                      itemCount: _items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final n = _items[i];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.notifications_active_outlined, color: AqaColors.green),
                            title: Text((n['title'] ?? '').toString(),
                                style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text(
                                '${(n['body'] ?? '').toString()}\n${_when(n['created_at'])}'
                                '${_isAdmin ? ' • ${n['audience']}' : ''}'),
                            isThreeLine: true,
                            trailing: _isAdmin
                                ? IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => _delete(n))
                                : null,
                          ),
                        );
                      },
                    ),
    );
  }
}
