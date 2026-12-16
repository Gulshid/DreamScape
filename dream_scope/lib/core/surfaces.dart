import 'package:flutter/material.dart';
import 'theme.dart';

class DreamPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const DreamPanel({super.key, required this.child, this.padding = const EdgeInsets.all(18)});
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xff1b2237), panel]),
      border: Border.all(color: outline)),
    child: child,
  );
}

class SectionHeading extends StatelessWidget {
  final String title, subtitle;
  const SectionHeading({super.key, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: Theme.of(context).textTheme.headlineMedium),
    const SizedBox(height: 5), Text(subtitle, style: const TextStyle(color: muted)),
  ]);
}
