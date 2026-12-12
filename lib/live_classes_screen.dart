import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'academy_info.dart';
import 'l10n.dart';
import 'roles.dart';
import 'theme.dart';
import 'util.dart';

String _hm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Live classes through Google Meet links.
/// Admin/teacher schedule a class (paste a Meet link); students tap "Join class".
class LiveClassesScreen extends StatefulWidget {
  const LiveClassesScreen({super.key, required this.role});
  final AppRole role;

  @override
  State<LiveClassesScreen> createState() => _LiveClassesScreenState();
}

class _LiveClassesScreenState extends State<LiveClassesScreen> {
  final _c = Supabase.instance.client;
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _rows = [];

  bool get _manage => widget.role != AppRole.student;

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
      final from = DateTime.now().toUtc().subtract(const Duration(hours: 3)).toIso8601String();
      final data = await _c
          .from('live_classes')
          .select('*, academy_batches(name)')
          .gte('starts_at', from)
          .order('starts_at');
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

  Future<void> _schedule() async {
    List<Map<String, dynamic>> batches;
    try {
      dynamic data;
      if (widget.role == AppRole.admin) {
        data = await _c.from('academy_batches').select('id, name').order('name');
      } else {
        data = await _c
            .from('academy_batches')
            .select('id, name')
            .eq('teacher_user_id', _c.auth.currentUser!.id)
            .order('name');
      }
      batches = List<Map<String, dynamic>>.from(data as List);
    } catch (e) {
      _msg('Could not load batches: $e');
      return;
    }
    if (!mounted) return;
    if (batches.isEmpty) {
      _msg(widget.role == AppRole.admin
          ? 'Create a batch first.'
          : 'No batch is assigned to you yet. Ask the admin.');
      return;
    }

    int? batchId = batches.first['id'] as int;
    final title = TextEditingController(text: 'Live class');
    final link = TextEditingController();
    final dur = TextEditingController(text: '50');
    DateTime date = DateTime.now();
    TimeOfDay time = TimeOfDay.fromDateTime(DateTime.now().add(const Duration(hours: 1)));

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Schedule class'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<int>(
                isExpanded: true,
                value: batchId,
                decoration: const InputDecoration(labelText: 'Batch'),
                items: [
                  for (final b in batches)
                    DropdownMenuItem<int>(value: b['id'] as int, child: Text((b['name'] ?? '').toString())),
                ],
                onChanged: (v) => setD(() => batchId = v),
              ),
              const SizedBox(height: 10),
              TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
              const SizedBox(height: 10),
              TextField(
                controller: link,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Google Meet link',
                  hintText: 'https://meet.google.com/abc-defg-hij',
                  helperText: 'meet.google.com → New meeting → copy the link',
                  helperMaxLines: 2,
                ),
              ),
              const SizedBox(height: 6),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Date: ${ymd(date)}'),
                trailing: const Icon(Icons.calendar_today_outlined),
                onTap: () async {
                  final d = await showDatePicker(
                      context: ctx,
                      initialDate: date,
                      firstDate: DateTime.now().subtract(const Duration(days: 1)),
                      lastDate: DateTime.now().add(const Duration(days: 365)));
                  if (d != null) setD(() => date = d);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Time: ${time.format(ctx)}'),
                trailing: const Icon(Icons.access_time),
                onTap: () async {
                  final t = await showTimePicker(context: ctx, initialTime: time);
                  if (t != null) setD(() => time = t);
                },
              ),
              TextField(
                controller: dur,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Duration (minutes)',
                  helperText: 'Free Google accounts: group calls stop at 60 minutes',
                  helperMaxLines: 2,
                ),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
          ],
        ),
      ),
    );

    var url = link.text.trim();
    final t = title.text.trim();
    final minutes = int.tryParse(dur.text.trim()) ?? 45;
    title.dispose();
    link.dispose();
    dur.dispose();
    if (ok != true) return;
    if (url.startsWith('meet.google.com/')) url = 'https://$url';
    if (!url.startsWith('https://meet.google.com/')) {
      _msg('Please paste a valid Google Meet link (https://meet.google.com/...).');
      return;
    }
    final start = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    try {
      await _c.from('live_classes').insert({
        'batch_id': batchId,
        'title': t.isEmpty ? 'Live class' : t,
        'meet_url': url,
        'starts_at': start.toUtc().toIso8601String(),
        'duration_min': minutes,
      });
      await _load();
    } catch (e) {
      _msg('Could not save: $e');
    }
  }

  Future<void> _delete(Map<String, dynamic> r) async {
    try {
      await _c.from('live_classes').delete().eq('id', r['id']);
      await _load();
    } catch (e) {
      _msg('Failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('tile.Live Classes')), actions: [
        const LangMenuButton(),
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
      ]),
      floatingActionButton: _manage
          ? FloatingActionButton.extended(
              onPressed: _schedule, icon: const Icon(Icons.add), label: const Text('Schedule'))
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
              : _rows.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                            context.tr(_manage ? 'live.none' : 'live.none_student'),
                            textAlign: TextAlign.center),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                      itemCount: _rows.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final r = _rows[i];
                        final start = DateTime.tryParse((r['starts_at'] ?? '').toString())?.toLocal();
                        final mins = (r['duration_min'] as int?) ?? 45;
                        final live = start != null &&
                            now.isAfter(start.subtract(const Duration(minutes: 10))) &&
                            now.isBefore(start.add(Duration(minutes: mins)));
                        final batch = ((r['academy_batches'] as Map?)?['name'] ?? '').toString();
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Expanded(
                                    child: Text((r['title'] ?? '').toString(),
                                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                                  ),
                                  if (live)
                                    Chip(
                                      label: Text(context.tr('live.now')),
                                      backgroundColor: Colors.red.withValues(alpha: 0.15),
                                      visualDensity: VisualDensity.compact,
                                      side: BorderSide.none,
                                    ),
                                  if (_manage)
                                    IconButton(
                                        icon: const Icon(Icons.delete_outline), onPressed: () => _delete(r)),
                                ]),
                                Text(batch),
                                const SizedBox(height: 4),
                                Text(
                                  start == null
                                      ? ''
                                      : '${context.tr('live.at')}: ${ymd(start)}  ${_hm(start)}  ·  $mins ${context.tr('live.dur')}',
                                  style: const TextStyle(fontWeight: FontWeight.w600, color: AqaColors.green),
                                ),
                                const SizedBox(height: 12),
                                FilledButton.icon(
                                  onPressed: () async {
                                    final ok = await openUrl((r['meet_url'] ?? '').toString());
                                    if (!ok && context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(SnackBar(content: Text(context.tr('cannot_open'))));
                                    }
                                  },
                                  icon: const Icon(Icons.videocam),
                                  label: Text(context.tr('live.join')),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
