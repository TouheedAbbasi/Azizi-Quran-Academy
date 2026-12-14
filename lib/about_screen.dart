import 'package:flutter/material.dart';

import 'arch.dart';
import 'l10n.dart';
import 'theme.dart';
import 'typography.dart';

const kFounderPhoto = 'assets/teachers/abdul_rab.jpg';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('about.title')), actions: const [LangMenuButton()]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 40),
        children: [
          Center(
            child: ArchBox(
              width: 236,
              height: 300,
              fill: AqaColors.cream,
              inset: 8,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: ClipPath(
                  clipper: const ArchClipper(),
                  child: Image.asset(kFounderPhoto, fit: BoxFit.cover, alignment: Alignment.topCenter),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(context.tr('t1.name'), textAlign: TextAlign.center, style: display(context, 27)),
          const SizedBox(height: 4),
          Text(context.tr('t1.role'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AqaColors.goldDark, fontWeight: FontWeight.w700, fontSize: 15.5)),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final k in const ['chip.founder', 'chip.hafiz', 'chip.qari', 'chip.teaches'])
                Chip(
                  label: Text(context.tr(k)),
                  backgroundColor: AqaColors.goldTint,
                  side: BorderSide.none,
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(context.tr('t1.bio'), style: const TextStyle(height: 1.65, fontSize: 15.5)),
          const SizedBox(height: 30),
          const Divider(),
          const SizedBox(height: 22),
          Text(context.tr('about.title'), style: display(context, 23)),
          const SizedBox(height: 10),
          Text(context.tr('about.p1'), style: const TextStyle(fontSize: 15.5, height: 1.65)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 8, 6),
            decoration: const BoxDecoration(
                border: BorderDirectional(start: BorderSide(color: AqaColors.gold, width: 3))),
            child: Text(context.tr('about.quote'),
                style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic, height: 1.55)),
          ),
          const SizedBox(height: 18),
          Text(context.tr('about.p2'), style: const TextStyle(fontSize: 15.5, height: 1.65)),
        ],
      ),
    );
  }
}
