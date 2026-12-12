import 'package:flutter/material.dart';

import 'l10n.dart';
import 'theme.dart';

const kFounderPhoto = 'assets/teachers/abdul_rab.jpg';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('about.title')), actions: const [LangMenuButton()]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: Image.asset('assets/logo.png', height: 120)),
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
          const SizedBox(height: 12),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: Image.asset(kFounderPhoto, fit: BoxFit.cover, alignment: Alignment.topCenter),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('t1.name'),
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AqaColors.green)),
                      const SizedBox(height: 2),
                      Text(context.tr('t1.role'),
                          style: const TextStyle(color: AqaColors.gold, fontWeight: FontWeight.w800, fontSize: 15)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final k in const ['chip.founder', 'chip.hafiz', 'chip.qari'])
                            Chip(
                              label: Text(context.tr(k)),
                              backgroundColor: AqaColors.green.withValues(alpha: 0.08),
                              side: BorderSide.none,
                              visualDensity: VisualDensity.compact,
                            ),
                          Chip(
                            avatar: const Icon(Icons.record_voice_over, size: 16, color: AqaColors.green),
                            label: Text(context.tr('chip.teaches')),
                            backgroundColor: AqaColors.gold.withValues(alpha: 0.2),
                            side: BorderSide.none,
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(context.tr('t1.bio'), style: const TextStyle(height: 1.6, fontSize: 15)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
