import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _db = Supabase.instance.client;

/// Admin: connect students/teachers to logins and put students into batches.
class EnrollmentScreen extends StatelessWidget {
  const EnrollmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Enrollment'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Student logins'),
              Tab(text: 'Batch teachers'),
              Tab(text: 'Batch students'),
            ],
          ),
        ),
        body: const TabBarView(children: [_StudentLogins(), _BatchTeachers(), _BatchStudents()]),
      ),
    );
  }
}

String _label(Map<String, dynamic> p) {
  final n = (p['full_name'] ?? '').toString();
  final e = (p['email'] ?? '').toString();
  return n.isEmpty ? e : '$n ($e)';
}

/// Returns null if cancelled, otherwise a one-item list holding the chosen id (or null for "none").
Future<List<String?>?> _pickProfile(BuildContext context, String title,
    List<Map<String, dynamic>> profiles, String? current) {
  String? chosen = current;
  return showDialog<List<String?>>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        title: Text(title),
        content: DropdownButtonFormField<String?>(
          isExpanded: true,
          value: chosen,
          items: [
            const DropdownMenuItem<String?>(value: null, child: Text('None')),
            for (final p in profiles)
              DropdownMenuItem<String?>(
                  value: p['id'] as String,
                  child: Text(_label(p), overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (v) => setD(() => chosen = v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, <String?>[chosen]), child: const Text('Save')),
        ],
      ),
    ),
  );
}

void _snack(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

// ---- Tab 1: link student record <-> login -----------------------------------
class _StudentLogins extends StatefulWidget {
  const _StudentLogins();
  @override
  State<_StudentLogins> createState() => _StudentLoginsState();
}

class _StudentLoginsState extends State<_StudentLogins> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _students = [];
  List<Map<String, dynamic>> _profiles = [];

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
      final s = await _db.from('academy_students').select('id, name, user_id').order('name');
      final p = await _db
          .from('profiles')
          .select('id, full_name, email')
          .eq('role', 'student')
          .eq('approval', 'approved')
          .order('full_name');
      if (!mounted) return;
      setState(() {
        _students = List<Map<String, dynamic>>.from(s as List);
        _profiles = List<Map<String, dynamic>>.from(p as List);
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

  Future<void> _edit(Map<String, dynamic> s) async {
    final r = await _pickProfile(
        context, 'Login for ${s['name']}', _profiles, s['user_id'] as String?);
    if (r == null) return;
    try {
      await _db.from('academy_students').update({'user_id': r.first}).eq('id', s['id']);
      await _load();
    } catch (e) {
      if (!mounted) return;
      _snack(context, 'Could not link (is this login already used by another student?): $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)));
    if (_students.isEmpty) return const Center(child: Text('No student records yet.'));
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: _students.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final s = _students[i];
        final linked = _profiles.where((p) => p['id'] == s['user_id']).toList();
        return ListTile(
          title: Text((s['name'] ?? '').toString()),
          subtitle: Text(linked.isEmpty ? 'No login linked' : _label(linked.first)),
          trailing: Icon(linked.isEmpty ? Icons.link_off : Icons.link),
          onTap: () => _edit(s),
        );
      },
    );
  }
}

// ---- Tab 2: batch teacher login ----------------------------------------------
class _BatchTeachers extends StatefulWidget {
  const _BatchTeachers();
  @override
  State<_BatchTeachers> createState() => _BatchTeachersState();
}

class _BatchTeachersState extends State<_BatchTeachers> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _batches = [];
  List<Map<String, dynamic>> _teachers = [];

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
      final b = await _db.from('academy_batches').select('id, name, teacher_user_id').order('name');
      final t = await _db
          .from('profiles')
          .select('id, full_name, email')
          .eq('role', 'teacher')
          .eq('approval', 'approved')
          .order('full_name');
      if (!mounted) return;
      setState(() {
        _batches = List<Map<String, dynamic>>.from(b as List);
        _teachers = List<Map<String, dynamic>>.from(t as List);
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

  Future<void> _edit(Map<String, dynamic> b) async {
    final r = await _pickProfile(
        context, 'Teacher for ${b['name']}', _teachers, b['teacher_user_id'] as String?);
    if (r == null) return;
    try {
      await _db.from('academy_batches').update({'teacher_user_id': r.first}).eq('id', b['id']);
      await _load();
    } catch (e) {
      if (!mounted) return;
      _snack(context, 'Failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)));
    if (_batches.isEmpty) return const Center(child: Text('No batches yet. Create batches first.'));
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: _batches.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final b = _batches[i];
        final t = _teachers.where((p) => p['id'] == b['teacher_user_id']).toList();
        return ListTile(
          title: Text((b['name'] ?? '').toString()),
          subtitle: Text(t.isEmpty ? 'No teacher assigned' : _label(t.first)),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () => _edit(b),
        );
      },
    );
  }
}

// ---- Tab 3: students in a batch ------------------------------------------------
class _BatchStudents extends StatefulWidget {
  const _BatchStudents();
  @override
  State<_BatchStudents> createState() => _BatchStudentsState();
}

class _BatchStudentsState extends State<_BatchStudents> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _batches = [];
  List<Map<String, dynamic>> _students = [];
  Set<int> _enrolled = {};
  int? _batchId;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final b = await _db.from('academy_batches').select('id, name').order('name');
      final s = await _db.from('academy_students').select('id, name').order('name');
      _batches = List<Map<String, dynamic>>.from(b as List);
      _students = List<Map<String, dynamic>>.from(s as List);
      if (_batches.isNotEmpty) {
        _batchId = _batches.first['id'] as int;
        await _loadEnrolled();
      }
      if (!mounted) return;
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadEnrolled() async {
    final r = await _db.from('batch_students').select('student_id').eq('batch_id', _batchId!);
    _enrolled = {for (final e in (r as List)) e['student_id'] as int};
  }

  Future<void> _toggle(int studentId, bool on) async {
    try {
      if (on) {
        await _db.from('batch_students').insert({'batch_id': _batchId, 'student_id': studentId});
        _enrolled.add(studentId);
      } else {
        await _db
            .from('batch_students')
            .delete()
            .eq('batch_id', _batchId!)
            .eq('student_id', studentId);
        _enrolled.remove(studentId);
      }
      if (mounted) setState(() {});
    } catch (e) {
      if (!mounted) return;
      _snack(context, 'Failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)));
    if (_batches.isEmpty) return const Center(child: Text('No batches yet. Create batches first.'));
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: DropdownButtonFormField<int>(
            isExpanded: true,
            value: _batchId,
            decoration: const InputDecoration(labelText: 'Batch'),
            items: [
              for (final b in _batches)
                DropdownMenuItem<int>(value: b['id'] as int, child: Text((b['name'] ?? '').toString())),
            ],
            onChanged: (v) async {
              setState(() {
                _batchId = v;
                _loading = true;
              });
              try {
                await _loadEnrolled();
              } catch (_) {}
              if (mounted) setState(() => _loading = false);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('${_enrolled.length} of ${_students.length} students enrolled'),
          ),
        ),
        Expanded(
          child: _students.isEmpty
              ? const Center(child: Text('No student records yet.'))
              : ListView(
                  children: [
                    for (final s in _students)
                      CheckboxListTile(
                        title: Text((s['name'] ?? '').toString()),
                        value: _enrolled.contains(s['id'] as int),
                        onChanged: (v) => _toggle(s['id'] as int, v ?? false),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
