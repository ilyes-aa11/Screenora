import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/session.dart';
import '../../l10n/l10n.dart';
import '../../state/family_controller.dart';
import '../../state/focus_timer_controller.dart';
import '../../state/navigation_controller.dart';
import '../../state/notification_controller.dart';
import '../../state/screen_time_controller.dart';
import '../../state/session_controller.dart';
import '../../state/settings_controller.dart';
import '../widgets/app_button.dart';
import '../widgets/brand_mark.dart';
import 'home_shell.dart';

/// Loads everything the signed-in user needs, then shows [HomeShell].
class HomeLoader extends StatefulWidget {
  const HomeLoader({super.key, required this.session});

  final Session session;

  @override
  State<HomeLoader> createState() => _HomeLoaderState();
}

class _HomeLoaderState extends State<HomeLoader> {
  late Future<void> _loading;

  @override
  void initState() {
    super.initState();
    _loading = _load();
  }

  Future<void> _load() async {
    final session = widget.session;
    final sessionController = context.read<SessionController>();
    final settings = context.read<SettingsController>();
    final screenTime = context.read<ScreenTimeController>();
    final family = context.read<FamilyController>();
    final notifications = context.read<NotificationController>();
    final timer = context.read<FocusTimerController>();
    context.read<NavigationController>().reset();

    await settings.loadForSession(session);
    await screenTime.load(session.storageKey);
    timer.setLength(screenTime.focusSettings.minutes);
    await notifications.load(session);

    switch (session) {
      case PersonalSession(:final email):
        await family.loadForParent(email);
      case ChildSession(:final code):
        final stillLinked = await family.loadForChild(code);
        // The parent removed this child or signed the device out.
        if (!stillLinked) await sessionController.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _loading,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _LoadingView();
        }
        if (snapshot.hasError) {
          return _ErrorView(onRetry: () => setState(() => _loading = _load()));
        }
        return const HomeShell();
      },
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandMark(),
            SizedBox(height: 24),
            SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.5)),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.loadErrorTitle, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                l.loadErrorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.colors.muted),
              ),
              const SizedBox(height: 18),
              AppButton(label: l.loadErrorRetry, onPressed: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}
