import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/icons/app_icon.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/app_fetch_service.dart';
import 'svg_icon.dart';

/// An app's real launcher icon, read from the device.
///
/// Shows a generic app tile while the icon loads, and when [appId] is `null`
/// or the app has no icon (for example an app that was uninstalled).
class AppBadge extends StatefulWidget {
  const AppBadge(this.appId, {super.key, this.size = 38});

  final String? appId;
  final double size;

  @override
  State<AppBadge> createState() => _AppBadgeState();
}

class _AppBadgeState extends State<AppBadge> {
  Future<Uint8List?>? _icon;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(AppBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appId != widget.appId) _load();
  }

  void _load() {
    final appId = widget.appId;
    _icon = appId == null ? null : AppFetchService.fetchAppIcon(appId);
  }

  @override
  Widget build(BuildContext context) {
    final appId = widget.appId;
    return FutureBuilder<Uint8List?>(
      future: _icon,
      initialData: appId == null ? null : AppFetchService.cachedAppIcon(appId),
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null) return _Placeholder(size: widget.size);
        return ClipRRect(
          borderRadius: BorderRadius.circular(widget.size * 0.29),
          child: Image.memory(
            bytes,
            width: widget.size,
            height: widget.size,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, __, ___) => _Placeholder(size: widget.size),
          ),
        );
      },
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.surfaceTint,
        borderRadius: BorderRadius.circular(size * 0.29),
      ),
      alignment: Alignment.center,
      child: SvgIcon(AppIcon.apps, size: size * 0.55, color: colors.ink),
    );
  }
}
