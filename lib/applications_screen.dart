import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'academy_info.dart';
import 'course_data.dart';
import 'theme.dart';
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

  static const _statuses = ['new', 'contacted', 'enrolled', 'closed'];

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
          .from('applications')
          .select()
          .order('created_at', ascending: false)
          .limit(300);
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
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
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
    return [
      for (final c in academyCourses)
        if (list.contains(c.id)) c.name[0],
    ].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Applications'), actions: [
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
      ]),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
              : _rows.isEmpty
                  ? const Center(child: Text('No applications yet.'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: _rows.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final r = _rows[i];
                        final phone = (r['phone'] ?? '').toString();
                        final digits = phone.replaceAll(RegExp(r'\D'), '');
                        final status = (r['status'] ?? 'new').toString();
                        final courses = _courseNames(r['courses']);
                        final msg = (r['message'] ?? '').toString();
                        final when = (r['created_at'] ?? '').toString();
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Expanded(
                                    child: Text((r['full_name'] ?? '').toString(),
                                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                  ),
                                  Chip(
                                    label: Text((r['kind'] ?? '').toString().toUpperCase()),
                                    visualDensity: VisualDensity.compact,
                                    backgroundColor: AqaColors.gold.withValues(alpha: 0.25),
                                    side: BorderSide.none,
                                  ),
                                ]),
                                Text('$phone · ${(r['city'] ?? '').toString()}'
                                    '${r['age'] != null ? ' · ${r['age']} yrs' : ''}'
                                    '${(r['gender'] ?? '').toString().isNotEmpty ? ' · ${r['gender']}' : ''}'),
                                if ((r['guardian_name'] ?? '').toString().isNotEmpty)
                                  Text('Guardian: ${r['guardian_name']}'),
                                if (courses.isNotEmpty) Text('Courses: $courses'),
                                if ((r['batch_type'] ?? '').toString().isNotEmpty) Text('Batch: ${r['batch_type']}'),
                                if ((r['timing'] ?? '').toString().isNotEmpty) Text('Timing: ${r['timing']}'),
                                if ((r['pay_utr'] ?? '').toString().isNotEmpty)
                                  Text(
                                    'Admission fee ₹${r['pay_amount']} · UTR ${r['pay_utr']} · ${r['pay_verified'] == true ? 'received' : 'check in PhonePe'}',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: r['pay_verified'] == true ? AqaColors.green : Colors.red.shade700),
                                  ),
                                if ((r['pay_utr'] ?? '').toString().isNotEmpty && r['pay_verified'] != true)
                                  TextButton.icon(
                                    onPressed: () => _verifyPay(r),
                                    icon: const Icon(Icons.verified_outlined, size: 18),
                                    label: const Text('Mark admission fee received'),
                                  ),
                                if (msg.isNotEmpty) Text('"$msg"'),
                                Text(when.length >= 10 ? when.substring(0, 10) : when,
                                    style: const TextStyle(fontSize: 11)),
                                const SizedBox(height: 6),
                                if (status != 'enrolled')
                                  TextButton.icon(
                                    onPressed: () => _createStudent(r),
                                    icon: const Icon(Icons.person_add_alt_1, size: 18),
                                    label: const Text('Create student record'),
                                  ),
                                Row(children: [
                                  IconButton(
                                    tooltip: 'WhatsApp',
                                    icon: const Icon(Icons.chat, color: Color(0xFF25D366)),
                                    onPressed: digits.isEmpty
                                        ? null
                                        : () => openWhatsApp(
                                            'Assalamu Alaikum, this is Azizi Quran Academy regarding your request.',
                                            number: digits),
                                  ),
                                  IconButton(
                                    tooltip: 'Call',
                                    icon: const Icon(Icons.call, color: AqaColors.green),
                                    onPressed: phone.isEmpty ? null : () => callNumber(phone),
                                  ),
                                  const Spacer(),
                                  DropdownButton<String>(
                                    value: _statuses.contains(status) ? status : 'new',
                                    underline: const SizedBox.shrink(),
                                    items: [
                                      for (final s in _statuses)
                                        DropdownMenuItem(value: s, child: Text(s)),
                                    ],
                                    onChanged: (v) {
                                      if (v != null) _setStatus(r, v);
                                    },
                                  ),
                                  IconButton(
                                      icon: const Icon(Icons.delete_outline), onPressed: () => _delete(r)),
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
