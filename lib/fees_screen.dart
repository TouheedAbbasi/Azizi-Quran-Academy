import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'pay_fee_sheet.dart';
import 'payments_review_screen.dart';
import 'roles.dart';
import 'theme.dart';
import 'ui_kit.dart';
import 'l10n.dart';
import 'util.dart';

class FeesScreen extends StatelessWidget {
  const FeesScreen({super.key, required this.role});
  final AppRole role;

  @override
  Widget build(BuildContext context) => _FeesList(admin: role == AppRole.admin);
}

class _FeesList extends StatefulWidget {
  const _FeesList({required this.admin});
  final bool admin;

  @override
  State<_FeesList> createState() => _FeesListState();
}

class _FeesListState extends State<_FeesList> {
  final _c = Supabase.instance.client;
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _rows = [];
  Map<int, double> _pending = {};
  int _filter = 0;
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
          .from('fee_records')
          .select('*, academy_students(name)')
          .order('period', ascending: false)
          .order('id', ascending: false);
      final pend = <int, double>{};
      try {
        final pays = await _c.from('fee_payments').select('fee_id, amount').eq('status', 'pending');
        for (final p in (pays as List)) {
          final id = p['fee_id'] as int;
          pend[id] = (pend[id] ?? 0) + toNum(p['amount']);
        }
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _rows = List<Map<String, dynamic>>.from(data as List);
        _pending = pend;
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

  String _state(Map<String, dynamic> r) {
    final due = toNum(r['amount_due']);
    final paid = toNum(r['amount_paid']);
    if (paid >= due) return 'Paid';
    return paid > 0 ? 'Partial' : 'Unpaid';
  }

  Future<void> _form({Map<String, dynamic>? rec}) async {
    List<Map<String, dynamic>> students = [];
    if (rec == null) {
      try {
        students = List<Map<String, dynamic>>.from(
            await _c.from('academy_students').select('id, name').order('name') as List);
      } catch (e) {
        _msg('Could not load students: $e');
        return;
      }
      if (students.isEmpty) {
        _msg('Add a student record first.');
        return;
      }
    }
    int? studentId;
    final now = DateTime.now();
    DateTime period = rec == null
        ? DateTime(now.year, now.month, 1)
        : (DateTime.tryParse((rec['period'] ?? '').toString()) ?? DateTime(now.year, now.month, 1));
    final desc = TextEditingController(text: (rec?['description'] ?? 'Monthly fee').toString());
    final due = TextEditingController(text: rec == null ? '' : money(toNum(rec['amount_due'])));
    final paid = TextEditingController(text: rec == null ? '0' : money(toNum(rec['amount_paid'])));
    final note = TextEditingController(text: (rec?['note'] ?? '').toString());

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(rec == null ? 'Add fee record' : 'Update fee record'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (rec == null)
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  value: studentId,
                  decoration: const InputDecoration(labelText: 'Student'),
                  items: [
                    for (final s in students)
                      DropdownMenuItem<int>(
                          value: s['id'] as int, child: Text((s['name'] ?? '').toString())),
                  ],
                  onChanged: (v) => setD(() => studentId = v),
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Month: ${ym(period)}'),
                trailing: const Icon(Icons.calendar_month_outlined),
                onTap: () async {
                  final d = await showDatePicker(
                      context: ctx,
                      initialDate: period,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100));
                  if (d != null) setD(() => period = DateTime(d.year, d.month, 1));
                },
              ),
              TextField(controller: desc, decoration: const InputDecoration(labelText: 'Description')),
              const SizedBox(height: 10),
              TextField(
                  controller: due,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Amount due')),
              const SizedBox(height: 10),
              TextField(
                  controller: paid,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Amount paid')),
              const SizedBox(height: 10),
              TextField(controller: note, decoration: const InputDecoration(labelText: 'Note (optional)')),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
          ],
        ),
      ),
    );

    final dueV = double.tryParse(due.text.trim());
    final paidV = double.tryParse(paid.text.trim()) ?? 0;
    final payload = <String, dynamic>{
      'period': ymd(period),
      'description': desc.text.trim().isEmpty ? 'Monthly fee' : desc.text.trim(),
      'amount_due': dueV,
      'amount_paid': paidV,
      'note': note.text.trim(),
      'paid_on': paidV > 0 ? ((rec?['paid_on'] ?? ymd(DateTime.now())).toString()) : null,
    };
    desc.dispose();
    due.dispose();
    paid.dispose();
    note.dispose();
    if (ok != true) return;
    if (dueV == null || dueV < 0) {
      _msg('Enter a valid amount due.');
      return;
    }
    try {
      if (rec == null) {
        if (studentId == null) {
          _msg('Select a student.');
          return;
        }
        payload['student_id'] = studentId;
        await _c.from('fee_records').insert(payload);
      } else {
        await _c.from('fee_records').update(payload).eq('id', rec['id']);
      }
      await _load();
    } catch (e) {
      _msg('Could not save: $e');
    }
  }

  Future<void> _generate() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Generate this month's fees?"),
        content: const Text(
            'Creates a fee record for every student in batches that have a monthly fee. Records that already exist are skipped.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Generate')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final n = await _c.rpc('generate_monthly_fees');
      await _load();
      _msg('$n fee records created');
    } catch (e) {
      _msg('Failed: $e');
    }
  }

  Future<void> _pay(Map<String, dynamic> r) async {
    final ok = await showPayFeeSheet(context, r);
    if (ok == true && mounted) _msg(context.tr('pay.sent'));
  }

  Future<void> _delete(Map<String, dynamic> r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete fee record?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _c.from('fee_records').delete().eq('id', r['id']);
      await _load();
    } catch (e) {
      _msg('Failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    double billed = 0;
    double collected = 0;
    for (final r in _rows) {
      billed += toNum(r['amount_due']);
      collected += toNum(r['amount_paid']);
    }
    final outstanding = billed - collected;
    return Scaffold(
      appBar: AppBar(title: Text(widget.admin ? 'Fees' : 'My Fees'), actions: [
        if (widget.admin)
          IconButton(tooltip: 'Generate monthly fees', icon: const Icon(Icons.auto_fix_high), onPressed: _generate),
        if (widget.admin)
          IconButton(
            tooltip: 'Verify payments',
            icon: Badge(
              isLabelVisible: _pending.isNotEmpty,
              label: Text('${_pending.length}'),
              child: const Icon(Icons.fact_check_outlined),
            ),
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentsReviewScreen()));
              _load();
            },
          ),
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
      ]),
      floatingActionButton: widget.admin
          ? FloatingActionButton.extended(
              onPressed: () => _form(), icon: const Icon(Icons.add), label: const Text('Add fee'))
          : null,
      body: StateBody(
        loading: _loading,
        error: _error,
        isEmpty: false,
        onRetry: _load,
        child: Builder(builder: (context) {
          final shown = _rows.where((r) {
            final st = _state(r);
            if (_filter == 1 && st != 'Unpaid') return false;
            if (_filter == 2 && st != 'Partial') return false;
            if (_filter == 3 && st != 'Paid') return false;
            if (_q.isNotEmpty) {
              final nm = ((r['academy_students'] as Map?)?['name'] ?? '').toString().toLowerCase();
              if (!nm.contains(_q.toLowerCase())) return false;
            }
            return true;
          }).toList();
          return RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
              children: [
                Row(children: [
                  Expanded(child: StatTile(value: '₹${money(billed)}', label: 'Billed')),
                  const SizedBox(width: 8),
                  Expanded(child: StatTile(value: '₹${money(collected)}', label: 'Paid', color: AqaColors.goldDark)),
                  const SizedBox(width: 8),
                  Expanded(child: StatTile(value: '₹${money(outstanding)}', label: 'Outstanding', color: const Color(0xFFB3261E), highlight: outstanding > 0)),
                ]),
                const SizedBox(height: 14),
                SizedBox(
                  height: 44,
                  child: FilterRow(labels: const ['All', 'Unpaid', 'Partial', 'Paid'], selected: _filter, onChanged: (i) => setState(() => _filter = i)),
                ),
                if (widget.admin)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 6),
                    child: SearchField(hint: 'Search student', onChanged: (v) => setState(() => _q = v.trim())),
                  ),
                const SizedBox(height: 8),
                if (shown.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      _rows.isEmpty
                          ? (widget.admin ? 'No fee records yet.' : 'No fee records.\nIf this looks wrong, ask the admin to link your login to your student record.')
                          : 'Nothing in this list.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                for (var i = 0; i < shown.length; i++) _feeCard(shown[i], i),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _feeCard(Map<String, dynamic> r, int i) {
    final st = _state(r);
    final tone = st == 'Paid' ? Tone.green : (st == 'Partial' ? Tone.gold : Tone.red);
    final due = toNum(r['amount_due']);
    final paid = toNum(r['amount_paid']);
    final name = ((r['academy_students'] as Map?)?['name'] ?? '(deleted student)').toString();
    final desc = (r['description'] ?? '').toString();
    final period = (r['period'] ?? '').toString().length >= 7 ? (r['period'] as String).substring(0, 7) : '';
    final pend = _pending[r['id']];
    return ItemCard(
      index: i,
      leading: Avatar(widget.admin ? name : desc, tone: tone),
      title: widget.admin ? name : desc,
      subtitle: widget.admin ? '$period  ·  $desc' : period,
      badges: [
        Pill(st, tone: tone),
        if (pend != null) Pill('Verifying ₹${money(pend)}', tone: Tone.gold),
      ],
      lines: ['Due ₹${money(due)}     Paid ₹${money(paid)}     Left ₹${money(due - paid)}'],
      trailing: widget.admin ? IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _delete(r)) : null,
      actions: (!widget.admin && st != 'Paid')
          ? [
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 18)),
                onPressed: () => _pay(r),
                child: Text(context.tr('pay.title')),
              ),
            ]
          : const [],
      onTap: widget.admin ? () => _form(rec: r) : null,
    );
  }

  Widget _total(String label, double v, Color c) => Column(children: [
        Text(money(v), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: c)),
        Text(label, style: const TextStyle(fontSize: 12)),
      ]);
}
