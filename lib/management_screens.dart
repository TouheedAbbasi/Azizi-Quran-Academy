import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'roles.dart';
import 'theme.dart';
import 'ui_kit.dart';
import 'motion.dart';

final _db = Supabase.instance.client;

class ManagementHub extends StatelessWidget {
  const ManagementHub({super.key, required this.role});
  final AppRole role;

  @override
  Widget build(BuildContext context) {
    final admin = role == AppRole.admin;
    final teacher = role == AppRole.teacher;
    final items = admin
        ? const [
            _HubItem('Students', Icons.school_outlined, 'students'),
            _HubItem('Teachers', Icons.person_outline, 'teachers'),
            _HubItem('Courses', Icons.menu_book_outlined, 'courses'),
            _HubItem('Batches', Icons.groups_outlined, 'batches'),
          ]
        : teacher
            ? const [_HubItem('My Batches', Icons.groups_outlined, 'batches')]
            : const [_HubItem('My Courses', Icons.menu_book_outlined, 'my_courses')];

    return Scaffold(
      appBar: AppBar(title: Text(admin ? 'Academy Management' : teacher ? 'My Batches' : 'My Courses')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.25,
        ),
        itemBuilder: (context, i) {
          final item = items[i];
          return Appear(
            index: i,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => RecordsScreen(kind: item.kind, title: item.title, role: role),
              )),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AqaColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AqaColors.line),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Avatar('', icon: item.icon, size: 46),
                  const SizedBox(height: 12),
                  Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HubItem {
  const _HubItem(this.title, this.icon, this.kind);
  final String title;
  final IconData icon;
  final String kind;
}

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key, required this.kind, required this.title, required this.role});
  final String kind;
  final String title;
  final AppRole role;

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  bool loading = true;
  String _q = '';
  String? error;
  List<Map<String, dynamic>> rows = [];

  String get table => switch (widget.kind) {
    'students' => 'academy_students',
    'teachers' => 'academy_teachers',
    'courses' => 'academy_courses',
    'batches' => 'academy_batches',
    'my_courses' => 'academy_courses',
    _ => 'academy_batches',
  };

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { loading = true; error = null; });
    try {
      final data = await _db.from(table).select().order('created_at', ascending: false);
      if (!mounted) return;
      setState(() { rows = List<Map<String, dynamic>>.from(data); loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { error = e.toString(); loading = false; });
    }
  }

  Future<void> _edit([Map<String, dynamic>? row]) async {
    if (widget.role != AppRole.admin) return;
    final name = TextEditingController(text: (row?['name'] ?? '') as String);
    final secondary = TextEditingController(text: (row?['contact'] ?? row?['description'] ?? row?['teacher_label'] ?? row?['detail'] ?? '').toString());
    final code = TextEditingController(text: (row?['course_label'] ?? row?['code'] ?? '').toString());
    final timing = TextEditingController(text: (row?['timing'] ?? '').toString());
    String btype = (row?['batch_type'] ?? '').toString();
    final mfeeV = row?['monthly_fee'];
    final mfee = TextEditingController(text: (mfeeV is num && mfeeV > 0) ? mfeeV.toString() : '');
    final status = TextEditingController(text: (row?['status'] ?? 'Active') as String);
    final formKey = GlobalKey<FormState>();
    final isCourse = widget.kind == 'courses';
    final isBatch = widget.kind == 'batches';
    final isStudent = widget.kind == 'students';
    final label = isStudent ? 'Student name' : widget.kind == 'teachers' ? 'Teacher name' : isCourse ? 'Course name' : 'Batch name';
    final saved = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(row == null ? 'Add $label' : 'Edit $label'),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(controller: name, decoration: InputDecoration(labelText: label), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
          if (widget.kind == 'students' || widget.kind == 'teachers')
            TextFormField(controller: secondary, decoration: const InputDecoration(labelText: 'Phone / contact')),
          if (isCourse)
            TextFormField(controller: secondary, decoration: const InputDecoration(labelText: 'Course description')),
          if (isBatch) ...[
            TextFormField(controller: code, decoration: const InputDecoration(labelText: 'Course name / course ID')),
            TextFormField(controller: secondary, decoration: const InputDecoration(labelText: 'Teacher name / teacher ID')),
            TextFormField(controller: timing, decoration: const InputDecoration(labelText: 'Class timing (e.g. 6:00-7:00 PM IST)')),
            DropdownButtonFormField<String>(
              value: btype.isEmpty ? null : btype,
              decoration: const InputDecoration(labelText: 'Batch type'),
              items: const [
                DropdownMenuItem(value: 'half', child: Text('Half batch (1-6 students)')),
                DropdownMenuItem(value: 'full', child: Text('Full batch (7-12 students)')),
              ],
              onChanged: (v) => btype = v ?? '',
            ),
            TextFormField(controller: mfee, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Monthly fee (INR)')),
          ],
          if (isStudent || widget.kind == 'teachers' || isBatch)
            TextFormField(controller: status, decoration: const InputDecoration(labelText: 'Status (Active / Inactive)')),
        ])),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () { if (formKey.currentState!.validate()) Navigator.pop(ctx, true); }, child: const Text('Save')),
      ],
    ));
    if (saved != true) return;
    final payload = <String, dynamic>{'name': name.text.trim()};
    if (widget.kind == 'students' || widget.kind == 'teachers') payload['contact'] = secondary.text.trim();
    if (isCourse) payload['description'] = secondary.text.trim();
    if (isBatch) { payload['course_label'] = code.text.trim(); payload['teacher_label'] = secondary.text.trim(); payload['timing'] = timing.text.trim(); payload['batch_type'] = btype; payload['monthly_fee'] = double.tryParse(mfee.text.trim()) ?? 0; }
    if (isStudent || widget.kind == 'teachers' || isBatch) payload['status'] = status.text.trim().isEmpty ? 'Active' : status.text.trim();
    try {
      if (row == null) { await _db.from(table).insert(payload); }
      else { await _db.from(table).update(payload).eq('id', row['id']); }
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e')));
    }
  }

  Future<void> _delete(Map<String, dynamic> row) async {
    if (widget.role != AppRole.admin) return;
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Delete record?'),
      content: Text('Delete "${row['name']}"? This cannot be undone.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
      ],
    ));
    if (ok != true) return;
    try { await _db.from(table).delete().eq('id', row['id']); await _load(); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Delete failed: $e'))); }
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = widget.role == AppRole.admin;
    final q = _q.toLowerCase();
    final shown = q.isEmpty
        ? rows
        : rows.where((r) => '${r['name']} ${r['contact']} ${r['course_label']} ${r['teacher_label']}'.toLowerCase().contains(q)).toList();
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))]),
      floatingActionButton: canEdit ? FloatingActionButton.extended(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('Add new')) : null,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: SearchField(hint: 'Search ${widget.title.toLowerCase()}', onChanged: (v) => setState(() => _q = v.trim())),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 6),
          child: Align(alignment: AlignmentDirectional.centerStart, child: Text('${shown.length} of ${rows.length}', style: const TextStyle(fontSize: 12.5))),
        ),
        Expanded(
          child: StateBody(
            loading: loading,
            error: error == null ? null : 'Could not load records.\n$error',
            isEmpty: shown.isEmpty,
            emptyText: rows.isEmpty ? 'No records yet.' : 'Nothing matches your search.',
            emptyIcon: _iconFor(widget.kind),
            onRetry: _load,
            child: RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                itemCount: shown.length,
                itemBuilder: (context, i) {
                  final r = shown[i];
                  final status = (r['status'] ?? '').toString();
                  final lines = <String>[
                    if ((r['course_label'] ?? '').toString().isNotEmpty) 'Course: ${r['course_label']}',
                    if ((r['teacher_label'] ?? '').toString().isNotEmpty) 'Teacher: ${r['teacher_label']}',
                    if ((r['timing'] ?? '').toString().isNotEmpty) 'Timing: ${r['timing']}',
                    if ((r['description'] ?? '').toString().isNotEmpty) r['description'].toString(),
                  ];
                  final contact = (r['contact'] ?? r['code'] ?? '').toString();
                  return ItemCard(
                    index: i,
                    leading: Avatar((r['name'] ?? '').toString(), icon: null, tone: status.toLowerCase() == 'inactive' ? Tone.grey : Tone.green),
                    title: (r['name'] ?? 'Untitled').toString(),
                    subtitle: contact.isEmpty ? null : contact,
                    badges: [
                      if (status.isNotEmpty) Pill(status, tone: status.toLowerCase() == 'active' ? Tone.green : Tone.grey),
                      if ((r['batch_type'] ?? '').toString().isNotEmpty) Pill(r['batch_type'] == 'half' ? 'Half batch' : 'Full batch', tone: Tone.gold),
                      if (r['monthly_fee'] is num && (r['monthly_fee'] as num) > 0) Pill('₹${r['monthly_fee']} / month', tone: Tone.gold),
                    ],
                    lines: lines,
                    trailing: canEdit
                        ? PopupMenuButton<String>(
                            onSelected: (v) => v == 'edit' ? _edit(r) : _delete(r),
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(value: 'delete', child: Text('Delete')),
                            ],
                          )
                        : null,
                    onTap: canEdit ? () => _edit(r) : null,
                  );
                },
              ),
            ),
          ),
        ),
      ]),
    );
  }

  IconData _iconFor(String kind) => switch (kind) {
    'students' => Icons.school_outlined,
    'teachers' => Icons.person_outline,
    'courses' => Icons.menu_book_outlined,
    _ => Icons.groups_outlined,
  };
}
