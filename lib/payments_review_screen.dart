import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'util.dart';

/// Admin: verify UPI payments submitted by students.
class PaymentsReviewScreen extends StatefulWidget {
  const PaymentsReviewScreen({super.key});

  @override
  State<PaymentsReviewScreen> createState() => _PaymentsReviewScreenState();
}

class _PaymentsReviewScreenState extends State<PaymentsReviewScreen> {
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
          .from('fee_payments')
          .select('*, academy_students(name), fee_records(description, period)')
          .eq('status', 'pending')
          .order('created_at');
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

  Future<void> _decide(Map<String, dynamic> p, bool approve) async {
    try {
      await _c.rpc('verify_fee_payment', params: {'p_id': p['id'], 'p_approve': approve});
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify payments'), actions: [
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
      ]),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
              : _rows.isEmpty
                  ? const Center(child: Text('No payments waiting for verification.'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: _rows.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final p = _rows[i];
                        final fee = p['fee_records'] as Map?;
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(((p['academy_students'] as Map?)?['name'] ?? '').toString(),
                                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                Text('₹${money(toNum(p['amount']))}  ·  ${fee?['description'] ?? ''}'
                                    ' ${(fee?['period'] ?? '').toString().length >= 7 ? (fee!['period'] as String).substring(0, 7) : ''}'),
                                SelectableText('UTR: ${p['utr']}',
                                    style: const TextStyle(fontWeight: FontWeight.w700)),
                                const Text('Match the UTR and amount in your PhonePe history before approving.',
                                    style: TextStyle(fontSize: 11.5)),
                                const SizedBox(height: 8),
                                Row(children: [
                                  FilledButton(
                                      style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                                      onPressed: () => _decide(p, true),
                                      child: const Text('Approve')),
                                  const SizedBox(width: 8),
                                  TextButton(onPressed: () => _decide(p, false), child: const Text('Reject')),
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
