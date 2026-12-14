import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'academy_info.dart';
import 'l10n.dart';
import 'theme.dart';
import 'util.dart';

/// UPI QR + "pay with app" + copy UPI ID. Works for guests (no login).
class UpiBox extends StatelessWidget {
  const UpiBox({super.key, required this.amount, this.note = 'Azizi Quran Academy'});
  final double amount;
  final String note;

  String get _link =>
      'upi://pay?pa=$kUpiId&pn=${Uri.encodeComponent(kUpiName)}&am=${amount.toStringAsFixed(2)}&cu=INR&tn=${Uri.encodeComponent(note)}';

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AqaColors.gold, width: 1.5),
        ),
        child: QrImageView(data: _link, size: 190, backgroundColor: Colors.white),
      ),
      const SizedBox(height: 8),
      Text('₹${money(amount)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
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
    ]);
  }
}
