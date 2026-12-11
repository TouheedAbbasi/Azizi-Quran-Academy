import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'roles.dart';
import 'theme.dart';
import 'util.dart';

const _keys = ['present', 'absent', 'late', 'leave'];

Color _statusColor(String? s) => switch (s) {
      'present' => AqaColors.green,
      'absent' => Colors.red.shade700,
      'late' => AqaColors.gold,
      _ => Colors.blueGrey,
    };

String _statusLabel(String s) => s[0].toUpperCase() + s.substring(1);

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key, required this.role});
  final AppRole role;

  @override
  Widget build(BuildContext context) => role == AppRole.student
      ? const _StudentAttendance()
      : _TakeAttendance(role: role);
}

/// Admin / teacher: mark attendance for a batch and date.
class _TakeAttendance extends StatefulWidget {
  const _TakeAttendance({required this.role});
  final AppRole role;

  @override
  State<_TakeAttendance> createState() => _TakeAttendanceState();
}

class _TakeAttendanceState extends State<_TakeAttendance> {
  final _c = Supabase.instance.client;
  List<Map<String, dynamic>> _batches = [];
  int? _batchId;
  DateTime _date = DateTime.now();
  List<Map<String, dynamic>> _roster = [];
  final Map<int, String> _status = {};
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  void _msg(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _init() async {
    try {
      dynamic data;
      if (widget.role == AppRole.admin) {
        data = await _c.from('academy_batches').select('id, name').order('name');
      } else {
        final uid = _c.auth.currentUser!.id;
        data = await _c
            .from('academy_batches')
            .select('id, name')
            .eq('teacher_user_id', uid)
            .order('name');
      }
      _batches = List<Map<String, dynamic>>.from(data as List);
      if (_batches.isEmpty) {
        if (!mounted) return;
        setState(() => _loading = false);
        return;
      }
      _batchId = _batches.first['id'] as int;
      await _loadRoster();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadRoster() async {
    if (_batchId == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await _c.rpc('batch_roster', params: {'p_batch_id': _batchId});
      final roster = List<Map<String, dynamic>>.from(r as List);
      final ex = await _c
          .from('attendance')
          .select('student_id, status')
          .eq('batch_id', _batchId!)
          .eq('date', ymd(_date));
      final saved = <int, String>{};
      for (final e in (ex as List)) {
        saved[e['student_id'] as int] = e['status'] as String;
      }
      _status.clear();
      for (final s in roster) {
        final id = s['student_id'] as int;
        _status[id] = saved[id] ?? 'present';
      }
      if (!mounted) return;
      setState(() {
        _roster = roster;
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

  void _shift(int days) {
    setState(() => _date = _date.add(Duration(days: days)));
    _loadRoster();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (d == null) return;
    setState(() => _date = d);
    _loadRoster();
  }

  Future<void> _save() async {
    if (_batchId == null || _roster.isEmpty) return;
    setState(() => _saving = true);
    try {
      final rows = [
        for (final s in _roster)
          {
            'batch_id': _batchId,
            'student_id': s['student_id'],
            'date': ymd(_date),
            'status': _status[s['student_id'] as int] ?? 'present',
          },
      ];
      await _c.from('attendance').upsert(rows, onConflict: 'batch_id,student_id,date');
      _msg('Attendance saved for ${ymd(_date)}');
    } catch (e) {
      _msg('Could not save: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final counts = {for (final k in _keys) k: _status.values.where((v) => v == k).length};
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: _batches.isEmpty && !_loading && _error == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  widget.role == AppRole.admin
                      ? 'No batches yet. Create a batch first.'
                      : 'No batch is assigned to you yet. Ask the admin.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: DropdownButtonFormField<int>(
                    isExpanded: true,
                    value: _batchId,
                    decoration: const InputDecoration(labelText: 'Batch'),
                    items: [
                      for (final b in _batches)
                        DropdownMenuItem<int>(
                            value: b['id'] as int, child: Text((b['name'] ?? '').toString())),
                    ],
                    onChanged: (v) {
                      setState(() => _batchId = v);
                      _loadRoster();
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(onPressed: () => _shift(-1), icon: const Icon(Icons.chevron_left)),
                    TextButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined, size: 18),
                      label: Text(ymd(_date)),
                    ),
                    IconButton(onPressed: () => _shift(1), icon: const Icon(Icons.chevron_right)),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('P ${counts['present']}  A ${counts['absent']}  L ${counts['late']}  Lv ${counts['leave']}',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      TextButton(
                        onPressed: _roster.isEmpty
                            ? null
                            : () => setState(() {
                                  for (final s in _roster) {
                                    _status[s['student_id'] as int] = 'present';
                                  }
                                }),
                        child: const Text('All present'),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('P Present · A Absent · L Late · Lv Leave', style: TextStyle(fontSize: 12)),
                  ),
                ),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _error != null
                          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
                          : _roster.isEmpty
                              ? const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(24),
                                    child: Text('No students enrolled in this batch.\nAdmin: Enrollment → Batch students.',
                                        textAlign: TextAlign.center),
                                  ),
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                                  itemCount: _roster.length,
                                  separatorBuilder: (_, __) => const Divider(height: 1),
                                  itemBuilder: (context, i) {
                                    final s = _roster[i];
                                    final id = s['student_id'] as int;
                                    final cur = _status[id] ?? 'present';
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      child: Row(
                                        children: [
                                          Expanded(
                                              child: Text((s['name'] ?? '').toString(),
                                                  style: const TextStyle(fontWeight: FontWeight.w600))),
                                          ToggleButtons(
                                            isSelected: [for (final k in _keys) cur == k],
                                            onPressed: (idx) => setState(() => _status[id] = _keys[idx]),
                                            constraints: const BoxConstraints(minWidth: 40, minHeight: 34),
                                            borderRadius: BorderRadius.circular(8),
                                            selectedColor: Colors.white,
                                            fillColor: _statusColor(cur),
                                            children: const [Text('P'), Text('A'), Text('L'), Text('Lv')],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: FilledButton(
                      onPressed: (_saving || _roster.isEmpty) ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: AqaColors.cream))
                          : const Text('Save attendance'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Student: own attendance history.
class _StudentAttendance extends StatefulWidget {
  const _StudentAttendance();

  @override
  State<_StudentAttendance> createState() => _StudentAttendanceState();
}

class _StudentAttendanceState extends State<_StudentAttendance> {
  final _c = Supabase.instance.client;
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _rows = [];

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
          .from('attendance')
          .select('date, status, academy_batches(name)')
          .order('date', ascending: false)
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

  @override
  Widget build(BuildContext context) {
    int n(String k) => _rows.where((r) => r['status'] == k).length;
    final present = n('present');
    final late = n('late');
    final absent = n('absent');
    final counted = present + late + absent;
    final pct = counted == 0 ? 0 : ((present + late) * 100 / counted).round();
    return Scaffold(
      appBar: AppBar(title: const Text('My Attendance'), actions: [
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
      ]),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
              : _rows.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                            'No attendance yet.\nIf this looks wrong, ask the admin to link your login to your student record.',
                            textAlign: TextAlign.center),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(children: [
                              Text('$pct%',
                                  style: const TextStyle(
                                      fontSize: 34, fontWeight: FontWeight.bold, color: AqaColors.green)),
                              const Text('Attendance (leave days not counted)'),
                              const SizedBox(height: 8),
                              Text('Present $present · Late $late · Absent $absent · Leave ${n('leave')}'),
                            ]),
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final r in _rows)
                          ListTile(
                            dense: true,
                            leading: CircleAvatar(
                                radius: 8, backgroundColor: _statusColor(r['status'] as String?)),
                            title: Text((r['date'] ?? '').toString()),
                            subtitle: Text(((r['academy_batches'] as Map?)?['name'] ?? '').toString()),
                            trailing: Text(_statusLabel((r['status'] ?? '').toString())),
                          ),
                      ],
                    ),
    );
  }
}
