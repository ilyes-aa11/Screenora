import 'dart:async';

import 'package:flutter/material.dart';

import 'api.dart';
import 'colors.dart';
import 'screens/dashboard.dart';
import 'screens/family.dart';
import 'screens/log_in.dart';
import 'screens/rules.dart';
import 'widgets/ui.dart';

void main() => runApp(const Screenora());

class Screenora extends StatelessWidget {
  const Screenora({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Screenora',
    debugShowCheckedModeBanner: false,
    theme: screenoraTheme(),
    home: const SessionScreen(),
  );
}

class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key});

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen>
    with WidgetsBindingObserver {
  final api = Api();
  Json? state;
  List<Json> children = [];
  Timer? timer;
  bool loading = true;
  bool refreshing = false;
  bool parental = false;
  int tab = 0;
  String? connection;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(restore());
    timer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (state != null &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        unawaited(refresh(measure: false));
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState value) {
    if (value == AppLifecycleState.resumed && state != null) {
      unawaited(refresh());
    }
  }

  Future<void> restore() async {
    try {
      final token = await Api.device.invokeMethod<String>('session', Api.url);
      if (token == null) return;
      await api.configure(token);
      final current = await api.request('GET', '/me');
      if (!mounted) return;
      setState(() {
        state = current;
        parental = current['role'] == 'parent';
      });
      await refresh();
    } catch (error) {
      if (error is ApiError && error.status == 401) {
        await api.configure(null);
      } else if (mounted)
        setState(() => connection = errorText(error));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> signIn(Json data) async {
    await api.configure(data['token'] as String);
    final current = data['device'] as Json;
    await api.cache(current);
    if (!mounted) return;
    setState(() {
      state = current;
      parental = current['role'] == 'parent';
      tab = 0;
      connection = null;
    });
    await refresh();
  }

  Future<void> refresh({bool measure = true}) async {
    if (refreshing || api.token == null) return;
    final session = api.token;
    refreshing = true;
    try {
      final current = measure
          ? await api.sync()
          : await api.request('GET', '/me');
      final family = current['role'] == 'parent'
          ? objects((await api.request('GET', '/family'))['devices'])
          : <Json>[];
      if (mounted && session == api.token) {
        setState(() {
          state = current;
          children = family;
          connection = null;
        });
      }
    } catch (error) {
      if (!mounted || session != api.token) return;
      if (error is ApiError && error.status == 401) {
        await api.configure(null);
        if (mounted) {
          setState(() {
            state = null;
            children = [];
          });
        }
      } else {
        setState(() => connection = errorText(error));
      }
    } finally {
      refreshing = false;
    }
  }

  Future<void> signOut() async {
    try {
      await api.request('DELETE', '/session');
      await api.configure(null);
      if (mounted) {
        setState(() {
          state = null;
          children = [];
        });
      }
    } catch (error) {
      if (mounted) showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = state;
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (current == null) {
      if (connection != null && api.token != null) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off, color: mint, size: 42),
                  Text(connection!, textAlign: TextAlign.center),
                  FilledButton(
                    onPressed: () {
                      setState(() => loading = true);
                      unawaited(restore());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      return AuthScreen(api, signIn);
    }
    final child = current['role'] == 'child';
    final parent = current['role'] == 'parent';
    final title = child
        ? 'Child'
        : parental
        ? 'Parental'
        : ['Dashboard', 'App Limits', 'Schedules'][tab];
    final pages = [
      Dashboard(current, api, refresh),
      Catalog(current, api, refresh),
      ScheduleList(current, api, refresh),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.spa_outlined, color: mint, size: 30),
            const SizedBox(width: 9),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Screenora', style: TextStyle(fontSize: 19)),
                Text(title, style: const TextStyle(color: mint, fontSize: 11)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sync now',
            onPressed: refresh,
            icon: const Icon(Icons.sync),
          ),
          if (!child)
            IconButton(
              tooltip: 'Sign out',
              onPressed: signOut,
              icon: const Icon(Icons.logout),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 630),
            child: Column(
              children: [
                if (parent)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 2, 18, 8),
                    child: ModePicker(
                      labels: const ['Personal', 'Parental'],
                      icons: const [
                        Icons.person_outline,
                        Icons.family_restroom,
                      ],
                      value: parental ? 1 : 0,
                      onChanged: (value) =>
                          setState(() => parental = value == 1),
                    ),
                  ),
                if (connection case final message?)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.cloud_off),
                    title: Text(message),
                    trailing: TextButton(
                      onPressed: refresh,
                      child: const Text('Retry'),
                    ),
                  ),
                Expanded(
                  child: child
                      ? ChildHome(current, api, refresh)
                      : parental
                      ? Family(children, api, refresh)
                      : pages[tab],
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: !child && !parental
          ? NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: (selected) =>
                  setState(() => tab = selected),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.grid_view),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(Icons.apps),
                  label: 'App Limits',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  label: 'Schedules',
                ),
              ],
            )
          : null,
    );
  }
}
