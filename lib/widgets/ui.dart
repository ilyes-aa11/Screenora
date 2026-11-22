import 'package:flutter/material.dart';

import '../api.dart';
import '../colors.dart';

class Panel extends StatelessWidget {
  const Panel({required this.child, this.color = surface, super.key});
  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(22),
    ),
    child: child,
  );
}

class Heading extends StatelessWidget {
  const Heading(this.title, [this.subtitle]);
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.headlineMedium),
      if (subtitle case final text?)
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(text, style: const TextStyle(color: muted)),
        ),
    ],
  );
}

class PageList extends StatelessWidget {
  const PageList(this.children, {this.onRefresh, super.key});
  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        for (final child in children)
          Padding(padding: const EdgeInsets.only(bottom: 14), child: child),
      ],
    );
    return onRefresh == null
        ? list
        : RefreshIndicator(onRefresh: onRefresh!, child: list);
  }
}

class ModePicker extends StatelessWidget {
  const ModePicker({
    required this.labels,
    required this.icons,
    required this.value,
    required this.onChanged,
    super.key,
  });
  final List<String> labels;
  final List<IconData> icons;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(30),
    ),
    padding: const EdgeInsets.all(4),
    child: Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Semantics(
              selected: i == value,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: i == value ? emerald : surface,
                  foregroundColor: i == value ? background : muted,
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                ),
                onPressed: () => onChanged(i),
                child: Wrap(
                  spacing: 5,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.center,
                  children: [Icon(icons[i], size: 16), Text(labels[i])],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class ScreenMeter extends StatelessWidget {
  const ScreenMeter(this.used, this.quota, {this.childMode = false, super.key});
  final int used;
  final int quota;
  final bool childMode;

  @override
  Widget build(BuildContext context) {
    final ratio = quota == 0 ? 0.0 : used / quota;
    final color = childMode || ratio >= 0.9 ? amber : mint;
    return Panel(
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.timelapse, color: color, size: 19),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'SCREEN TIME',
                  style: TextStyle(
                    color: muted,
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Text(
                quota == 0 ? 'No daily limit' : 'Quota · ${span(quota)}',
                style: const TextStyle(color: muted),
              ),
            ],
          ),
          const SizedBox(height: 17),
          SizedBox.square(
            dimension: 178,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: ratio.clamp(0, 1).toDouble(),
                  strokeWidth: 12,
                  strokeCap: StrokeCap.round,
                  color: color,
                  backgroundColor: raised,
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'TODAY',
                        style: TextStyle(color: muted, letterSpacing: 1),
                      ),
                      Text(
                        span(used),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      if (quota > 0)
                        Text(
                          '${(ratio * 100).round()}% of quota',
                          style: TextStyle(color: color),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
        ],
      ),
    );
  }
}

void showError(BuildContext context, Object error) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(errorText(error))));

Future<bool> confirm(BuildContext context, String title, String action) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
