import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme.dart';
import 'util.dart';

/// Admin: academy summary numbers.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _c = Supabase.instance.client;
  bool _loading = true;
  String? _error;
  final List<MapEntry<String, String>> _stats = [];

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

  Future<String> _safeCount(String t, String c, Object v) async {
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
      final att = await _c.from('attendance').select('status').gte('date', since);
      final attList = att as List;
      final present = attList.where((r) => r['status'] == 'present' || r['status'] == 'late').length;
      final absent = attList.where((r) => r['status'] == 'absent').length;
      final counted = present + absent;
      final rate = counted == 0 ? '-' : '${(present * 100 / counted).round()}%';

      final fees = await _c.from('fee_records').select('amount_due, amount_paid');
      double billed = 0;
      double paid = 0;
      for (final f in (fees as List)) {
        billed += toNum(f['amount_due']);
        paid += toNum(f['amount_paid']);
      }

      final stats = <MapEntry<String, String>>[
        MapEntry('Student records', '${await _count('academy_students')}'),
        MapEntry('Active students', '${await _count('academy_students', 'status', 'Active')}'),
        MapEntry('Teachers', '${await _count('academy_teachers')}'),
        MapEntry('Courses', '${await _count('academy_courses')}'),
        MapEntry('Batches', '${await _count('academy_batches')}'),
        MapEntry('Attendance rate (30 days)', rate),
        MapEntry('Fees billed', money(billed)),
        MapEntry('Fees collected', money(paid)),
        MapEntry('Fees outstanding', money(billed - paid)),
        MapEntry('Certificates issued', '${await _count('certificates')}'),
        MapEntry('Books published', '${await _count('academy_materials', 'is_published', true)}'),
        MapEntry('Pending approvals', '${await _count('profiles', 'approval', 'pending')}'),
        MapEntry('New applications', await _safeCount('applications', 'status', 'new')),
      ];
      if (!mounted) return;
      setState(() {
        _stats
          ..clear()
          ..addAll(stats);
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
    return Scaffold(
      appBar: AppBar(title: const Text('Reports'), actions: [
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
      ]),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
              : GridView.count(
                  padding: const EdgeInsets.all(16),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    for (final s in _stats)
                      Card(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(s.value,
                                style: const TextStyle(
                                    fontSize: 28, fontWeight: FontWeight.bold, color: AqaColors.green)),
                            const SizedBox(height: 4),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(s.key, textAlign: TextAlign.center),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
    );
  }
}
