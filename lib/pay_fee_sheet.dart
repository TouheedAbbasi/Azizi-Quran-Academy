import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'academy_info.dart';
import 'l10n.dart';
import 'theme.dart';
import 'util.dart';

/// Student pays by UPI (QR / app) and submits the UTR for the admin to verify.
Future<bool?> showPayFeeSheet(BuildContext context, Map<String, dynamic> fee) =>
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AqaColors.cream,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _PaySheet(fee: fee),
    );

class _PaySheet extends StatefulWidget {
  const _PaySheet({required this.fee});
  final Map<String, dynamic> fee;

  @override
  State<_PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends State<_PaySheet> {
  late final double _outstanding;
  late final TextEditingController _amount;
  final _utr = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _outstanding = toNum(widget.fee['amount_due']) - toNum(widget.fee['amount_paid']);
    _amount = TextEditingController(text: money(_outstanding));
  }

  @override
  void dispose() {
    _amount.dispose();
    _utr.dispose();
    super.dispose();
  }

  String get _link {
    final am = (double.tryParse(_amount.text.trim()) ?? _outstanding).toStringAsFixed(2);
    return 'upi://pay?pa=$kUpiId&pn=${Uri.encodeComponent(kUpiName)}&am=$am&cu=INR'
        '&tn=${Uri.encodeComponent('Azizi Quran Academy fee')}';
  }

  Future<void> _submit() async {
    final amt = double.tryParse(_amount.text.trim()) ?? 0;
    final utr = _utr.text.trim();
    if (amt <= 0 || utr.length < 6) {
      setState(() => _error = context.tr('pay.err'));
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await Supabase.instance.client.from('fee_payments').insert({
        'fee_id': widget.fee['id'],
        'student_id': widget.fee['student_id'],
        'amount': amt,
        'utr': utr,
      });
      if (mounted) Navigator.pop(context, true);
    } on PostgrestException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.code == '23505' ? context.tr('pay.dup') : e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.tr('pay.title'),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AqaColors.green)),
            const SizedBox(height: 4),
            Text('${context.tr('pay.outstanding')}: ₹${money(_outstanding)}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.tr('pay.step1'), style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(context.tr('pay.step2'), style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(context.tr('pay.step3'), style: const TextStyle(fontWeight: FontWeight.w600)),
              ]),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(10),
              color: Colors.white,
              child: QrImageView(data: _link, size: 190, backgroundColor: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(context.tr('pay.scan'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5)),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () async {
                final ok = await openUrl(_link);
                if (!ok && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('cannot_open'))));
                }
              },
              icon: const Icon(Icons.account_balance_wallet_outlined),
              label: Text(context.tr('pay.btn')),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(const ClipboardData(text: kUpiId));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('pay.copied'))));
                }
              },
              icon: const Icon(Icons.copy),
              label: Text('${context.tr('pay.copy')}  ($kUpiId)', textDirection: TextDirection.ltr),
            ),
            const SizedBox(height: 4),
            Text(context.tr('pay.hint_fail'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5)),
            const Divider(height: 28),
            Text(context.tr('pay.after'), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: context.tr('pay.amount'), prefixText: '₹ '),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _utr,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(labelText: context.tr('pay.utr')),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AqaColors.gold, foregroundColor: AqaColors.greenDark),
              onPressed: _sending ? null : _submit,
              child: _sending
                  ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : Text(context.tr('pay.submit'), style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
            TextButton.icon(
              onPressed: () => openWhatsApp(context.tr('wa.greeting')),
              icon: const Icon(Icons.chat, color: Color(0xFF25D366)),
              label: Text(context.tr('pay.intl'), textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}
