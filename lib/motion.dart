import 'package:flutter/material.dart';

/// Light fade-and-rise entrance. Later items start a little later. Respects "reduce motion".
class Appear extends StatelessWidget {
  const Appear({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return child;
    final i = index > 10 ? 10 : index;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 280 + i * 55),
      curve: Curves.easeOutCubic,
      builder: (c, v, ch) =>
          Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (1 - v) * 14), child: ch)),
      child: child,
    );
  }
}
