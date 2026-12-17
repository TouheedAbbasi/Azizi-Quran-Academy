import 'package:flutter/material.dart';

import 'motion.dart';
import 'theme.dart';
import 'typography.dart';

/// Shared building blocks for the admin / teacher / student screens.
enum Tone { green, gold, red, grey }

Color toneColor(Tone t) => switch (t) {
      Tone.green => AqaColors.green,
      Tone.gold => AqaColors.goldDark,
      Tone.red => const Color(0xFFB3261E),
      Tone.grey => const Color(0xFF5F6B64),
    };

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.tone = Tone.grey});
  final String text;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final c = toneColor(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c)),
    );
  }
}

class Avatar extends StatelessWidget {
  const Avatar(this.label, {super.key, this.icon, this.tone = Tone.green, this.size = 44});
  final String label;
  final IconData? icon;
  final Tone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = toneColor(tone);
    final t = label.trim();
    final initial = t.isEmpty ? '?' : String.fromCharCode(t.runes.first).toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: c.withValues(alpha: 0.14)),
      child: icon != null
          ? Icon(icon, color: c, size: size * 0.5)
          : Text(initial, style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: size * 0.4)),
    );
  }
}

class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.badges = const [],
    this.lines = const [],
    this.trailing,
    this.actions = const [],
    this.onTap,
    this.index = 0,
  });
  final Widget? leading;
  final String title;
  final String? subtitle;
  final List<Widget> badges;
  final List<String> lines;
  final Widget? trailing;
  final List<Widget> actions;
  final VoidCallback? onTap;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Appear(
      index: index,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: AqaColors.card,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AqaColors.line)),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 12)],
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, height: 1.25)),
                      if (subtitle != null && subtitle!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(subtitle!,
                              style: TextStyle(fontSize: 13, color: AqaColors.ink.withValues(alpha: 0.7))),
                        ),
                      if (badges.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 7),
                          child: Wrap(spacing: 6, runSpacing: 4, children: badges),
                        ),
                    ]),
                  ),
                  if (trailing != null) trailing!,
                ]),
                for (final l in lines)
                  if (l.isNotEmpty)
                    Padding(padding: const EdgeInsets.only(top: 6), child: Text(l, style: const TextStyle(fontSize: 13.5, height: 1.35))),
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(spacing: 4, runSpacing: 0, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class StateBody extends StatelessWidget {
  const StateBody({
    super.key,
    required this.loading,
    this.error,
    required this.isEmpty,
    this.emptyText = '',
    this.emptyIcon = Icons.inbox_outlined,
    this.onRetry,
    required this.child,
  });
  final bool loading;
  final String? error;
  final bool isEmpty;
  final String emptyText;
  final IconData emptyIcon;
  final VoidCallback? onRetry;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.error_outline, size: 44, color: Color(0xFFB3261E)),
            const SizedBox(height: 10),
            Text(error!, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 14),
              FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(0, 44)), onPressed: onRetry, child: const Text('Try again')),
            ],
          ]),
        ),
      );
    }
    if (isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(emptyIcon, size: 54, color: AqaColors.gold),
            const SizedBox(height: 12),
            Text(emptyText, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, height: 1.4)),
          ]),
        ),
      );
    }
    return child;
  }
}

class FilterRow extends StatelessWidget {
  const FilterRow({super.key, required this.labels, required this.selected, required this.onChanged});
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 44,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            for (var i = 0; i < labels.length; i++)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  label: Text(labels[i]),
                  selected: selected == i,
                  showCheckmark: false,
                  selectedColor: AqaColors.goldTint,
                  backgroundColor: AqaColors.card,
                  side: BorderSide(color: selected == i ? AqaColors.gold : AqaColors.line),
                  labelStyle: TextStyle(fontWeight: selected == i ? FontWeight.w700 : FontWeight.w500),
                  onSelected: (_) => onChanged(i),
                ),
              ),
          ],
        ),
      );
}

class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.hint, required this.onChanged});
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
        onChanged: onChanged,
        decoration: InputDecoration(hintText: hint, prefixIcon: const Icon(Icons.search), isDense: true),
      );
}

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.value, required this.label, this.color = AqaColors.green, this.onTap, this.highlight = false});
  final String value;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: highlight ? AqaColors.goldTint : AqaColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: highlight ? AqaColors.gold : AqaColors.line),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: display(context, 24, color: color)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 12, height: 1.25)),
          ]),
        ),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.fromLTRB(4, 22, 4, 10), child: Text(text, style: display(context, 19)));
}
