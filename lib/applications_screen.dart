import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'academy_info.dart';
import 'course_data.dart';
import 'theme.dart';
import 'ui_kit.dart';
import 'util.dart';

/// Admin: admission / inquiry / demo requests from the public app.
class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  final _c = Supabase.instance.client;
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _rows = [];
  int _filter = 0;
  String _q = '';
  static const _statuses = ['all', 'new', 'contacted', 'enrolled', 'closed'];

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
      final data = await _c.from('applications').select().order('created_at', ascending: false).limit(300);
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

  Future<void> _setStatus(Map<String, dynamic> r, String s) async {
    try {
      await _c.from('applications').update({'status': s}).eq('id', r['id']);
      await _load();
    } catch (e) {
      _msg('Failed: $e');
    }
  }

  Future<void> _verifyPay(Map<String, dynamic> r) async {
    try {
      await _c.from('applications').update({'pay_verified': true}).eq('id', r['id']);
      await _load();
    } catch (e) {
      _msg('Failed: $e');
    }
  }

  Future<void> _createStudent(Map<String, dynamic> r) async {
    try {
      final st = await _c
          .from('academy_students')
          .insert({'name': r['full_name'], 'contact': r['phone'], 'status': 'Active'})
          .select('id')
          .single();
      if (r['pay_verified'] == true) {
        final t = DateTime.now();
        await _c.from('fee_records').insert({
          'student_id': st['id'],
          'period': ymd(DateTime(t.year, t.month, 1)),
          'description': 'Admission fee',
          'amount_due': kAdmissionFee,
          'amount_paid': kAdmissionFee,
          'paid_on': ymd(t),
        });
      }
      await _c.from('applications').update({'status': 'enrolled'}).eq('id', r['id']);
      _msg('Student record created. Link the login and batch in Enrollment.');
      await _load();
    } catch (e) {
      _msg('Failed: $e');
    }
  }

  Future<void> _delete(Map<String, dynamic> r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete application?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(0, 44)), onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _c.from('applications').delete().eq('id', r['id']);
      await _load();
    } catch (e) {
      _msg('Failed: $e');
    }
  }

  String _courseNames(dynamic ids) {
    final list = (ids is List) ? ids.map((e) => e.toString()).toList() : <String>[];
    return [for (final c in academyCourses) if (list.contains(c.id)) c.name[0]].join(', ');
  }

  Tone _statusTone(String s) => switch (s) {
        'new' => Tone.gold,
        'contacted' => Tone.grey,
        'enrolled' => Tone.green,
        _ => Tone.grey,
      };

  @override
  Widget build(BuildContext context) {
    int count(String s) => s == 'all' ? _rows.length : _rows.where((r) => r['status'] == s).length;
    final labels = [for (final s in _statuses) '${s[0].toUpperCase()}${s.substring(1)} (${count(s)})'];
    final list = _rows.where((r) {
      if (_filter != 0 && r['status'] != _statuses[_filter]) return false;
      if (_q.isEmpty) return true;
      return '${r['full_name']} ${r['phone']} ${r['city']}'.toLowerCase().contains(_q.toLowerCase());
    }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Applications'), actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 8), child: SearchField(hint: 'Search name, phone or city', onChanged: (v) => setState(() => _q = v.trim()))),
        FilterRow(labels: labels, selected: _filter, onChanged: (i) => setState(() => _filter = i)),
        const SizedBox(height: 8),
        Expanded(
          child: StateBody(
            loading: _loading,
            error: _error,
            isEmpty: list.isEmpty,
            emptyText: _rows.isEmpty ? 'No applications yet.' : 'Nothing in this list.',
            emptyIcon: Icons.mark_email_unread_outlined,
            onRetry: _load,
            child: RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final r = list[i];
                  final phone = (r['phone'] ?? '').toString();
                  final digits = phone.replaceAll(RegExp(r'\D'), '');
                  final status = (r['status'] ?? 'new').toString();
                  final kind = (r['kind'] ?? '').toString();
                  final utr = (r['pay_utr'] ?? '').toString();
                  final verified = r['pay_verified'] == true;
                  final msg = (r['message'] ?? '').toString();
                  final when = (r['created_at'] ?? '').toString();
                  final courses = _courseNames(r['courses']);
                  final more = <String>[
                    if (courses.isNotEmpty) 'Courses: $courses',
                    if ((r['batch_type'] ?? '').toString().isNotEmpty) 'Batch: ${r['batch_type']}',
                    if ((r['timing'] ?? '').toString().isNotEmpty) 'Timing: ${r['timing']}',
                    if ((r['guardian_name'] ?? '').toString().isNotEmpty) 'Guardian: ${r['guardian_name']}',
                    if (msg.isNotEmpty) '"$msg"',
                  ];
                  return ItemCard(
                    index: i,
                    leading: Avatar((r['full_name'] ?? '').toString(), tone: _statusTone(status)),
                    title: (r['full_name'] ?? '').toString(),
                    subtitle: [
                      phone,
                      (r['city'] ?? '').toString(),
                      if (r['age'] != null) '${r['age']} yrs',
                      if (when.length >= 10) when.substring(0, 10),
                    ].where((e) => e.isNotEmpty).join('  ·  '),
                    badges: [
                      Pill(kind, tone: kind == 'admission' ? Tone.green : (kind == 'demo' ? Tone.gold : Tone.grey)),
                      Pill(status, tone: _statusTone(status)),
                      if (utr.isNotEmpty) Pill(verified ? 'Fee ₹${r['pay_amount']} received' : 'Fee ₹${r['pay_amount']} to check', tone: verified ? Tone.green : Tone.red),
                    ],
                    lines: [...more, if (utr.isNotEmpty) 'UTR: $utr'],
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) => v == 'delete' ? _delete(r) : _setStatus(r, v),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'contacted', child: Text('Mark contacted')),
                        PopupMenuItem(value: 'enrolled', child: Text('Mark enrolled')),
                        PopupMenuItem(value: 'closed', child: Text('Mark closed')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                    actions: [
                      IconButton(
                        tooltip: 'WhatsApp',
                        icon: const Icon(Icons.chat, color: Color(0xFF25D366)),
                        onPressed: digits.isEmpty ? null : () => openWhatsApp('Assalamu Alaikum, this is Azizi Quran Academy regarding your request.', number: digits),
                      ),
                      IconButton(
                        tooltip: 'Call',
                        icon: const Icon(Icons.call, color: AqaColors.green),
                        onPressed: phone.isEmpty ? null : () => callNumber(phone),
                      ),
                      if (utr.isNotEmpty && !verified)
                        TextButton.icon(onPressed: () => _verifyPay(r), icon: const Icon(Icons.verified_outlined, size: 18), label: const Text('Fee received')),
                      if (status != 'enrolled')
                        TextButton.icon(onPressed: () => _createStudent(r), icon: const Icon(Icons.person_add_alt_1, size: 18), label: const Text('Create student')),
                    ],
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
