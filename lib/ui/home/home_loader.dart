import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/session.dart';
import '../../data/services/family_alert_service.dart';
import '../../l10n/l10n.dart';
import '../../state/family/family_cubit.dart';
import '../../state/navigation/navigation_cubit.dart';
import '../../state/notifications/notifications_cubit.dart';
import '../../state/screen_time/screen_time_cubit.dart';
import '../../state/session/session_cubit.dart';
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

  @override
  void didUpdateWidget(covariant HomeLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session != widget.session) {
      FamilyAlertService.configure(widget.session, context.read<FamilyCubit>().state.children);
    }
  }

  Future<void> _load() async {
    final session = widget.session;
    final sessionCubit = context.read<SessionCubit>();
    final screenTime = context.read<ScreenTimeCubit>();
    final family = context.read<FamilyCubit>();
    final notifications = context.read<NotificationsCubit>();
    context.read<NavigationCubit>().reset();

    await screenTime.load(session.storageKey);
    await notifications.load(session);

    switch (session) {
      case PersonalSession(:final email, :final parentalModeEnabled):
        // With a backend, child routes need family mode on the account.
        if (parentalModeEnabled) {
          await family.loadForParent(email);
        } else {
          family.clear();
        }
      case ChildSession():
        final stillLinked = await family.loadForChild(session);
        // The parent removed this child or signed the device out.
        if (!stillLinked) {
          await sessionCubit.signOut();
          return;
        }
        await family.reportDevice(session, screenTime.state.apps);
    }
    if (mounted && sessionCubit.state.session == widget.session) {
      await FamilyAlertService.configure(widget.session, family.state.children);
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
        return BlocListener<FamilyCubit, FamilyState>(
          listenWhen: (previous, next) => previous.children != next.children,
          listener: (_, state) => FamilyAlertService.configure(widget.session, state.children),
          child: const HomeShell(),
        );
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
