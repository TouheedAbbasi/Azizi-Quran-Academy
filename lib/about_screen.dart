import 'package:flutter/material.dart';

import 'l10n.dart';
import 'theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final teachers = [
      ('AR', 't1'),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('about.title')), actions: const [LangMenuButton()]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: Image.asset('assets/logo.png', height: 130)),
          const SizedBox(height: 16),
          Text(context.tr('about.p1'), style: const TextStyle(fontSize: 15, height: 1.6)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 12),
            decoration: const BoxDecoration(
              border: BorderDirectional(start: BorderSide(color: AqaColors.gold, width: 4)),
            ),
            child: Text(context.tr('about.quote'),
                style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic, height: 1.5)),
          ),
          const SizedBox(height: 16),
          Text(context.tr('about.p2'), style: const TextStyle(fontSize: 15, height: 1.6)),
          const SizedBox(height: 24),
          Text(context.tr('teachers.title'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AqaColors.green)),
          const SizedBox(height: 10),
          for (final t in teachers)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AqaColors.green,
                      child: Text(t.$1,
                          style: const TextStyle(
                              color: AqaColors.gold, fontSize: 20, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr('${t.$2}.name'),
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                          Text(context.tr('${t.$2}.role'),
                              style: const TextStyle(color: AqaColors.gold, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text(context.tr('${t.$2}.bio'), style: const TextStyle(height: 1.5)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
