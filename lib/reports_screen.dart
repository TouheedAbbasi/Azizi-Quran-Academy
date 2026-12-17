import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme.dart';
import 'ui_kit.dart';
import 'util.dart';

/// Admin: the academy at a glance.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _c = Supabase.instance.client;
  bool _loading = true;
  String? _error;
  final Map<String, String> _v = {};
  double _rate = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<int> _count(String table, [String? col, Object? val]) async {
    dynamic data;
    if (col == null) {
      data = await _c.from(table).select('id');
    } else {
      data = await _c.from(table).select('id').eq(col, val as Object);
    }
    return (data as List).length;
  }

  Future<String> _safe(String t, [String? c, Object? v]) async {
    try {
      return '${await _count(t, c, v)}';
    } catch (_) {
      return '-';
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final since = ymd(DateTime.now().subtract(const Duration(days: 30)));
      final att = (await _c.from('attendance').select('status').gte('date', since)) as List;
      final present = att.where((r) => r['status'] == 'present' || r['status'] == 'late').length;
      final absent = att.where((r) => r['status'] == 'absent').length;
      final counted = present + absent;
      final fees = (await _c.from('fee_records').select('amount_due, amount_paid')) as List;
      double billed = 0, paid = 0;
      for (final f in fees) {
        billed += toNum(f['amount_due']);
        paid += toNum(f['amount_paid']);
      }
      final v = <String, String>{
        'students': await _safe('academy_students'),
        'active': await _safe('academy_students', 'status', 'Active'),
        'teachers': await _safe('academy_teachers'),
        'logins': await _safe('profiles'),
        'courses': await _safe('academy_courses'),
        'batches': await _safe('academy_batches'),
        'billed': money(billed),
        'paid': money(paid),
        'left': money(billed - paid),
        'apps': await _safe('applications', 'status', 'new'),
        'cert': await _safe('certificates'),
        'books': await _safe('academy_materials', 'is_published', true),
        'live': await _safe('live_classes'),
      };
      if (!mounted) return;
      setState(() {
        _v
          ..clear()
          ..addAll(v);
        _rate = counted == 0 ? 0 : present / counted;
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

  Widget _grid(List<StatTile> tiles) => GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.1,
        children: tiles,
      );

  @override
  Widget build(BuildContext context) {
    String g(String k) => _v[k] ?? '-';
    return Scaffold(
      appBar: AppBar(title: const Text('Reports'), actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))]),
      body: StateBody(
        loading: _loading,
        error: _error,
        isEmpty: false,
        onRetry: _load,
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              const SectionTitle('Money'),
              Row(children: [
                Expanded(child: StatTile(value: '₹${g('billed')}', label: 'Billed')),
                const SizedBox(width: 8),
                Expanded(child: StatTile(value: '₹${g('paid')}', label: 'Collected', color: AqaColors.goldDark)),
                const SizedBox(width: 8),
                Expanded(child: StatTile(value: '₹${g('left')}', label: 'Outstanding', color: const Color(0xFFB3261E))),
              ]),
              const SectionTitle('Attendance (last 30 days)'),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AqaColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AqaColors.line)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${(_rate * 100).round()}%', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AqaColors.green)),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(value: _rate, minHeight: 8, backgroundColor: AqaColors.line, color: AqaColors.green),
                  ),
                ]),
              ),
              const SectionTitle('People'),
              _grid([
                StatTile(value: g('students'), label: 'Student records'),
                StatTile(value: g('active'), label: 'Active students'),
                StatTile(value: g('teachers'), label: 'Teachers'),
                StatTile(value: g('logins'), label: 'App accounts'),
              ]),
              const SectionTitle('Academy'),
              _grid([
                StatTile(value: g('courses'), label: 'Courses'),
                StatTile(value: g('batches'), label: 'Batches'),
                StatTile(value: g('live'), label: 'Live classes scheduled'),
                StatTile(value: g('cert'), label: 'Certificates issued'),
                StatTile(value: g('books'), label: 'Books published'),
                StatTile(value: g('apps'), label: 'New applications', highlight: g('apps') != '0' && g('apps') != '-'),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
