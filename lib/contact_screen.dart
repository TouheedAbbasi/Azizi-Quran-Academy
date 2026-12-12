import 'package:flutter/material.dart';

import 'academy_info.dart';
import 'l10n.dart';
import 'theme.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  Future<void> _open(BuildContext context, Future<bool> Function() f) async {
    final ok = await f();
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('cannot_open'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget tile(IconData icon, Color color, String title, String sub, VoidCallback onTap) => Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(backgroundColor: color, child: Icon(icon, color: Colors.white)),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: sub.isEmpty ? null : Text(sub, textDirection: TextDirection.ltr),
            onTap: onTap,
          ),
        );
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('contact.title')), actions: const [LangMenuButton()]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(context.tr('contact.sub'), style: const TextStyle(fontSize: 15)),
          const SizedBox(height: 14),
          tile(Icons.chat, const Color(0xFF25D366), context.tr('whatsapp'), kWhatsAppDisplay,
              () => _open(context, () => openWhatsApp(context.tr('wa.greeting')))),
          tile(Icons.email_outlined, AqaColors.green, context.tr('email'), kEmail, () => _open(context, openEmail)),
          tile(Icons.camera_alt_outlined, const Color(0xFFC13584), context.tr('instagram'), '@$kInstagram',
              () => _open(context, openInstagram)),
          tile(Icons.share_outlined, AqaColors.green, context.tr('share.friend'), '',
              () => shareText(context.tr('share.text'))),
        ],
      ),
    );
  }
}
