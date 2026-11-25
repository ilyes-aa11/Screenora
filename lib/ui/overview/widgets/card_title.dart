import 'package:flutter/material.dart';

import '../../../core/icons/app_icon.dart';
import '../../widgets/feature_icon.dart';

/// Icon tile + title used at the top of overview cards.
class CardTitle extends StatelessWidget {
  const CardTitle({super.key, required this.icon, required this.title, required this.tone});

  final AppIcon icon;
  final String title;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FeatureIcon(icon, tone: tone, size: 32),
        const SizedBox(width: 10),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
