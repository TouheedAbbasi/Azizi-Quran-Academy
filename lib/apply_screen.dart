import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'academy_info.dart';
import 'course_data.dart';
import 'l10n.dart';
import 'theme.dart';
import 'typography.dart';
import 'upi_box.dart';

/// Admission / inquiry / free-demo form. Works without login.
class ApplyScreen extends StatefulWidget {
  const ApplyScreen({super.key, this.demo = false, this.inquiry = false, this.courseId});
  final bool demo;
  final bool inquiry;
  final String? courseId;

  @override
  State<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends State<ApplyScreen> {
  final _name = TextEditingController();
  final _guardian = TextEditingController();
  final _phone = TextEditingController();
  final _age = TextEditingController();
  final _city = TextEditingController();
  final _message = TextEditingController();
  final _utr = TextEditingController();
  final Set<String> _courses = {};
  late bool _admission;
  late bool _demo;
  String _gender = '';
  String _timing = '';
  String _batchType = '';
  bool _sending = false;
  bool _payStage = false;
  bool _payLater = false;
  bool _done = false;
  bool _failed = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _demo = widget.demo;
    _admission = !(widget.demo || widget.inquiry);
    if (widget.courseId != null) _courses.add(widget.courseId!);
  }

  @override
  void dispose() {
    _name.dispose();
    _guardian.dispose();
    _phone.dispose();
    _age.dispose();
    _city.dispose();
    _message.dispose();
    _utr.dispose();
    super.dispose();
  }

  String get _kind => _demo ? 'demo' : (_admission ? 'admission' : 'inquiry');

  String _whatsAppText() {
    final names = [
      for (final c in academyCourses)
        if (_courses.contains(c.id)) c.name[0],
    ];
    return '${_kind.toUpperCase()} - Azizi Quran Academy\n'
        'Name: ${_name.text.trim()}\n'
        'Guardian: ${_guardian.text.trim()}\n'
        'Phone: ${_phone.text.trim()}\n'
        'Gender: $_gender | Age: ${_age.text.trim()} | City: ${_city.text.trim()}\n'
        'Timing: $_timing | Batch: $_batchType\n'
        'Courses: ${names.join(', ')}\n'
        '${_message.text.trim()}';
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final phone = _phone.text.trim();
    if (name.length < 2 || phone.replaceAll(RegExp(r'\D'), '').length < 6) {
      setState(() => _error = context.tr('apply.err_req'));
      return;
    }
    if (_admission && !_demo && _courses.isEmpty) {
      setState(() => _error = context.tr('apply.err_course'));
      return;
    }
    if (_kind == 'admission' && !_payStage) {
      setState(() {
        _payStage = true;
        _error = null;
      });
      return;
    }
    final utr = _payLater ? '' : _utr.text.trim();
    if (_payStage && !_payLater && utr.length < 6) {
      setState(() => _error = context.tr('pay.err'));
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
      _failed = false;
    });
    final row = <String, dynamic>{
      'kind': _kind,
      'full_name': name,
      'guardian_name': _guardian.text.trim(),
      'phone': phone,
      'gender': _gender,
      'age': int.tryParse(_age.text.trim()),
      'city': _city.text.trim(),
      'courses': _courses.toList(),
      'timing': _timing,
      'batch_type': _batchType,
      'message': _message.text.trim(),
      'pay_amount': utr.isEmpty ? 0 : kAdmissionFee,
      'pay_utr': utr,
    };
    try {
      await Supabase.instance.client.from('applications').insert(row);
      if (!mounted) return;
      setState(() => _done = true);
    } catch (e) {
      if (!mounted) return;
      final dup = e is PostgrestException && e.code == '23505';
      setState(() {
        _error = context.tr(dup ? 'pay.dup' : 'apply.err_send');
        _failed = !dup;
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _reset() {
    _name.clear();
    _guardian.clear();
    _phone.clear();
    _age.clear();
    _city.clear();
    _message.clear();
    _utr.clear();
    setState(() {
      _courses.clear();
      _gender = '';
      _timing = '';
      _batchType = '';
      _payStage = false;
      _payLater = false;
      _done = false;
      _error = null;
      _failed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.canPop(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('apply.title')),
        actions: const [LangMenuButton()],
      ),
      body: SafeArea(
        child: _done ? _thanks(context, canPop) : (_payStage ? _payView(context) : _form(context)),
      ),
    );
  }

  Widget _thanks(BuildContext context, bool canPop) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_outline, size: 76, color: AqaColors.green),
              const SizedBox(height: 14),
              Text(context.tr('thanks.t'),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AqaColors.green)),
              const SizedBox(height: 8),
              Text(context.tr('thanks.b'), textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: canPop ? () => Navigator.pop(context) : _reset,
                child: Text(context.tr('btn.back')),
              ),
            ],
          ),
        ),
      );

  Widget _payView(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(context.tr('pay.admission_title'), style: display(context, 24)),
        const SizedBox(height: 6),
        Text(context.tr('pay.admission_note'), style: const TextStyle(height: 1.5)),
        const SizedBox(height: 14),
        for (final k in const ['pay.step1', 'pay.step2', 'pay.step3'])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(context.tr(k), style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        const SizedBox(height: 16),
        Center(child: UpiBox(amount: kAdmissionFee.toDouble())),
        const SizedBox(height: 18),
        TextField(
          controller: _utr,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(labelText: context.tr('pay.utr')),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
        if (_failed) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => openWhatsApp(_whatsAppText()),
            icon: const Icon(Icons.chat),
            label: Text(context.tr('btn.send_wa')),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AqaColors.gold, foregroundColor: AqaColors.greenDark),
          onPressed: _sending
              ? null
              : () {
                  setState(() => _payLater = false);
                  _submit();
                },
          child: _sending
              ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
              : Text(context.tr('pay.submit_app'), style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        TextButton(
          onPressed: _sending
              ? null
              : () {
                  setState(() => _payLater = true);
                  _submit();
                },
          child: Text(context.tr('pay.later')),
        ),
        TextButton(
          onPressed: () => setState(() {
            _payStage = false;
            _error = null;
          }),
          child: Text(context.tr('pay.edit')),
        ),
      ],
    );
  }

  Widget _form(BuildContext context) {
    InputDecoration dec(String key, {String? hint}) =>
        InputDecoration(labelText: context.tr(key), hintText: hint);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(context.tr('apply.sub')),
        const SizedBox(height: 14),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: true, label: Text(context.tr('tab.admission'))),
            ButtonSegment(value: false, label: Text(context.tr('tab.inquiry'))),
          ],
          selected: {_admission},
          onSelectionChanged: (s) => setState(() {
            _admission = s.first;
            if (_admission) _demo = false;
          }),
        ),
        if (_demo)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Card(
              color: AqaColors.gold.withValues(alpha: 0.2),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  const Icon(Icons.play_circle_outline, color: AqaColors.green),
                  const SizedBox(width: 10),
                  Expanded(child: Text(context.tr('demo.banner'))),
                ]),
              ),
            ),
          ),
        const SizedBox(height: 16),
        TextField(controller: _name, textCapitalization: TextCapitalization.words, decoration: dec('f.name')),
        const SizedBox(height: 14),
        TextField(controller: _guardian, textCapitalization: TextCapitalization.words, decoration: dec('f.guardian')),
        const SizedBox(height: 14),
        TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: dec('f.phone', hint: '+91…')),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          value: _gender.isEmpty ? null : _gender,
          isExpanded: true,
          decoration: dec('f.gender'),
          hint: Text(context.tr('f.select')),
          items: [
            DropdownMenuItem(value: 'male', child: Text(context.tr('f.male'))),
            DropdownMenuItem(value: 'female', child: Text(context.tr('f.female'))),
          ],
          onChanged: (v) => setState(() => _gender = v ?? ''),
        ),
        const SizedBox(height: 14),
        TextField(controller: _age, keyboardType: TextInputType.number, decoration: dec('f.age')),
        const SizedBox(height: 14),
        TextField(controller: _city, textCapitalization: TextCapitalization.words, decoration: dec('f.city')),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(context.tr('f.courses'),
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AqaColors.green)),
                ),
                for (final c in academyCourses)
                  CheckboxListTile(
                    dense: true,
                    value: _courses.contains(c.id),
                    title: Text(pick(context, c.name)),
                    onChanged: (v) => setState(() {
                      if (v == true) {
                        _courses.add(c.id);
                      } else {
                        _courses.remove(c.id);
                      }
                    }),
                  ),
              ],
            ),
          ),
        ),
        if (_admission && _courses.isNotEmpty) ...[
          const SizedBox(height: 10),
          Card(
            color: AqaColors.gold.withValues(alpha: 0.18),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Builder(builder: (_) {
                final c = academyCourses.where((x) => _courses.contains(x.id)).fold<int>(0, (a, x) => a + x.fee);
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(context.tr('est.title'), style: const TextStyle(fontWeight: FontWeight.w800, color: AqaColors.green)),
                  const SizedBox(height: 4),
                  Text('${context.tr('est.courses')} ₹$c + ${context.tr('est.adm')} ₹$kAdmissionFee = ₹${c + kAdmissionFee}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ]);
              }),
            ),
          ),
        ],
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          value: _batchType.isEmpty ? null : _batchType,
          isExpanded: true,
          decoration: dec('f.batch'),
          hint: Text(context.tr('f.select')),
          items: [
            DropdownMenuItem(value: 'half', child: Text(context.tr('batch.half'))),
            DropdownMenuItem(value: 'full', child: Text(context.tr('batch.full'))),
          ],
          onChanged: (v) => setState(() => _batchType = v ?? ''),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          value: _timing.isEmpty ? null : _timing,
          isExpanded: true,
          decoration: dec('f.timing'),
          hint: Text(context.tr('f.select')),
          items: [
            for (final k in const ['slot.1', 'slot.2', 'slot.3', 'slot.4', 'slot.5', 'f.any'])
              DropdownMenuItem(value: trEn(k), child: Text(context.tr(k))),
          ],
          onChanged: (v) => setState(() => _timing = v ?? ''),
        ),
        const SizedBox(height: 14),
        TextField(controller: _message, maxLines: 4, decoration: dec('f.message')),
        if (_error != null) ...[
          const SizedBox(height: 14),
          Text(_error!, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
        if (_failed) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () async {
              final ok = await openWhatsApp(_whatsAppText());
              if (!ok && context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(context.tr('cannot_open'))));
              }
            },
            icon: const Icon(Icons.chat),
            label: Text(context.tr('btn.send_wa')),
          ),
        ],
        const SizedBox(height: 18),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: AqaColors.gold, foregroundColor: AqaColors.greenDark),
          onPressed: _sending ? null : _submit,
          child: _sending
              ? const SizedBox(
                  height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
              : Text(context.tr('btn.send'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
