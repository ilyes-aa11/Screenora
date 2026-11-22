import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../api.dart';
import '../colors.dart';
import '../widgets/ui.dart';
import 'rules.dart';

int usedMinutes(Json device) {
  final history = numbers(device['report']['history']);
  return history.isEmpty ? 0 : history.last ~/ 60;
}

int quotaMinutes(Json device) {
  final report = device['report'] as Json;
  final policy = device['policy'] as Json;
  final quota = policy['quota'] as int;
  return quota == 0
      ? 0
      : quota +
            (policy['bonusDate'] == report['date']
                ? policy['bonus'] as int
                : 0);
}

List<Json> installedApps(Json device) =>
    [...objects(device['report']['apps'])]..sort((a, b) {
      final usage = (b['seconds'] as int).compareTo(a['seconds'] as int);
      return usage == 0
          ? (a['name'] as String).compareTo(b['name'] as String)
          : usage;
    });

Json? effectiveLimit(Json device, Json app) {
  final policy = device['policy'] as Json;
  final rule = policy['limits'][app['id']] as Json?;
  final bonuses = policy['appBonuses'] as Json?;
  final bonus = bonuses?[app['id']] as int? ?? 0;
  if (rule == null ||
      bonus == 0 ||
      policy['bonusDate'] != device['report']['date']) {
    return rule;
  }
  return {...rule, 'minutes': (rule['minutes'] as int) + bonus};
}

String category(Json app) => switch (app['category']) {
  0 => 'Gaming',
  1 || 2 || 3 => 'Entertainment',
  4 => 'Social',
  6 || 7 => 'Productivity',
  _ => 'Utilities',
};

class AppRow extends StatelessWidget {
  const AppRow(this.app, this.rule, {this.onTap, this.weekday, super.key});
  final Json app;
  final Json? rule;
  final VoidCallback? onTap;
  final int? weekday;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (category(app)) {
      'Gaming' => (Icons.sports_esports_outlined, violet),
      'Entertainment' => (Icons.play_circle_outline, coral),
      'Social' => (Icons.people_outline, violet),
      'Productivity' => (Icons.grid_view, mint),
      _ => (Icons.apps_outlined, amber),
    };
    final used = app['seconds'] as int;
    final limit = rule?['minutes'] as int?;
    final today = weekday == null || numbers(rule?['days']).contains(weekday);
    final blocked = rule?['blocked'] == true;
    final ratio = limit == null || !today
        ? null
        : limit == 0
        ? 1.0
        : used / (limit * 60);
    final status = blocked
        ? 'Blocked'
        : limit == null
        ? 'No limit'
        : !today
        ? 'Off today'
        : ratio! >= 1 && rule?['lock'] == true
        ? 'Locked'
        : 'Limit · ${span(limit)}';
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withValues(alpha: .14),
                    foregroundColor: color,
                    child: Icon(icon, size: 20),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app['name'] as String,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          category(app),
                          style: const TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        span(used ~/ 60),
                        style: TextStyle(
                          color: blocked ? coral : color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        status,
                        style: const TextStyle(color: muted, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
              if (ratio != null && !blocked)
                Padding(
                  padding: const EdgeInsets.only(top: 11),
                  child: LinearProgressIndicator(
                    value: ratio.clamp(0.0, 1.0),
                    borderRadius: BorderRadius.circular(5),
                    color: ratio >= 1
                        ? coral
                        : ratio > .8
                        ? amber
                        : mint,
                    backgroundColor: raised,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class PermissionCard extends StatelessWidget {
  const PermissionCard(this.report, {super.key});
  final Json report;

  @override
  Widget build(BuildContext context) {
    final usage = report['usage'] == true;
    final guard = report['guard'] == true;
    if (usage && guard) return const SizedBox.shrink();
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Android Setup',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          if (!usage)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.insights, color: mint),
              title: const Text('Enable Usage Access'),
              subtitle: const Text(
                'Reads installed app names and screen time. Linked parents can view both.',
              ),
              onTap: () => Api.device.invokeMethod<void>('usageSettings'),
            ),
          if (!guard)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.shield_outlined, color: mint),
              title: const Text('Enable Screenora Guard'),
              subtitle: const Text(
                'Enable Screenora in Accessibility to return to Home when a restricted app opens.',
              ),
              onTap: () => Api.device.invokeMethod<void>('guardSettings'),
            ),
        ],
      ),
    );
  }
}

class WeeklyBalance extends StatelessWidget {
  const WeeklyBalance(this.report, {super.key});
  final Json report;

  @override
  Widget build(BuildContext context) {
    final supplied = numbers(report['history']);
    final history = supplied.isEmpty ? List.filled(7, 0) : supplied;
    final maximum = math.max(1, history.reduce(math.max));
    final weekday = report['weekday'] as int;
    final average = history.reduce((a, b) => a + b) ~/ 420;
    return Panel(
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.bar_chart, color: mint),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Weekly Balance',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                'Daily avg · ${span(average)}',
                style: const TextStyle(fontSize: 11, color: muted),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Semantics(
                    label:
                        '${dayNames[(weekday + i) % 7]}, ${span(history[i] ~/ 60)}',
                    child: Column(
                      children: [
                        Container(
                          height: 70,
                          width: 24,
                          alignment: Alignment.bottomCenter,
                          decoration: BoxDecoration(
                            color: raised,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Container(
                            height: history[i] / maximum * 70,
                            decoration: BoxDecoration(
                              color: i == 6 ? amber : emerald,
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          dayNames[(weekday + i) % 7],
                          style: const TextStyle(color: muted, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class Dashboard extends StatelessWidget {
  const Dashboard(this.device, this.api, this.refresh, {super.key});
  final Json device;
  final Api api;
  final Future<void> Function() refresh;

  @override
  Widget build(BuildContext context) {
    final report = device['report'] as Json;
    final apps = installedApps(device)
        .where((app) => (app['seconds'] as int) > 0)
        .take(4);
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 18
        ? 'Good afternoon'
        : 'Good evening';
    final quota = quotaMinutes(device);
    final used = usedMinutes(device);
    return PageList([
      Heading(
        '$greeting, ${(device['name'] as String).split(' ').first}',
        quota == 0
            ? null
            : used >= quota
            ? 'Daily screen time target reached'
            : '${span(quota - used)} remaining today',
      ),
      if (report['usage'] != true || report['guard'] != true)
        PermissionCard(report),
      ScreenMeter(used, quota),
      WeeklyBalance(report),
      Text('Top Applications', style: Theme.of(context).textTheme.titleLarge),
      if (apps.isEmpty)
        const Panel(
          child: Text('App usage will appear here after you use your apps.'),
        ),
      for (final app in apps)
        AppRow(
          app,
          effectiveLimit(device, app),
          weekday: report['weekday'] as int,
          onTap: () async {
            if (await editLimit(context, device, app, api) != null) {
              await refresh();
            }
          },
        ),
    ], onRefresh: refresh);
  }
}

class Catalog extends StatefulWidget {
  const Catalog(
    this.device,
    this.api,
    this.refresh, {
    this.remote = false,
    this.onDevice,
    super.key,
  });
  final Json device;
  final Api api;
  final bool remote;
  final Future<void> Function() refresh;
  final ValueChanged<Json>? onDevice;

  @override
  State<Catalog> createState() => _CatalogState();
}

class _CatalogState extends State<Catalog> {
  String search = '';
  String filter = 'All';
  bool byUsage = true;
  bool busy = false;

  Future<void> quota(int minutes) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final device = await widget.api.request(
        'PUT',
        devicePath(widget.device, 'quota'),
        {'minutes': minutes.clamp(0, 1440)},
      );
      if (!widget.remote) await widget.api.cache(device);
      widget.onDevice?.call(device);
      await widget.refresh();
    } catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.device['report'] as Json;
    final policy = widget.device['policy'] as Json;
    final apps = installedApps(widget.device);
    final groups = ['All', ...apps.map(category).toSet().toList()..sort()];
    final shown = apps
        .where(
          (app) =>
              (filter == 'All' || category(app) == filter) &&
              (app['name'] as String).toLowerCase().contains(search),
        )
        .toList();
    if (!byUsage) {
      shown.sort(
        (a, b) => (a['name'] as String).toLowerCase().compareTo(
          (b['name'] as String).toLowerCase(),
        ),
      );
    }
    final allotment = policy['quota'] as int;
    return PageList([
      Heading(
        widget.remote ? 'Daily App Allowances' : 'All Applications',
        '${apps.length} installed · ${report['guard'] == true ? 'Shield active' : 'Shield off'}',
      ),
      TextField(
        onChanged: (value) =>
            setState(() => search = value.trim().toLowerCase()),
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          labelText: 'Search installed apps',
        ),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final group in groups)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(group),
                  selected: filter == group,
                  onSelected: (_) => setState(() => filter = group),
                ),
              ),
          ],
        ),
      ),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              value: allotment > 0,
              contentPadding: EdgeInsets.zero,
              title: const Text('Daily Screen Time Limit'),
              subtitle: const Text('Overall allowance across tracked apps'),
              onChanged: busy ? null : (active) => quota(active ? 270 : 0),
            ),
            if (allotment > 0) ...[
              Text(
                span(allotment),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              LinearProgressIndicator(
                value: (usedMinutes(widget.device) / allotment)
                    .clamp(0, 1)
                    .toDouble(),
                borderRadius: BorderRadius.circular(6),
                backgroundColor: raised,
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Used today · ${span(usedMinutes(widget.device))}',
                      style: const TextStyle(color: muted),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Reduce by 15 minutes',
                    onPressed: busy ? null : () => quota(allotment - 15),
                    icon: const Icon(Icons.remove),
                  ),
                  IconButton(
                    tooltip: 'Add 15 minutes',
                    onPressed: busy ? null : () => quota(allotment + 15),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
      Row(
        children: [
          Expanded(
            child: Text(
              '${(policy['limits'] as Map).length} metered',
              style: const TextStyle(color: muted),
            ),
          ),
          TextButton.icon(
            onPressed: () => setState(() => byUsage = !byUsage),
            icon: const Icon(Icons.sort),
            label: Text(byUsage ? 'Sort · Usage' : 'Sort · Name'),
          ),
        ],
      ),
      if (shown.isEmpty) const Panel(child: Text('No applications found.')),
      for (final app in shown)
        AppRow(
          app,
          effectiveLimit(widget.device, app),
          weekday: report['weekday'] as int,
          onTap: () async {
            final next = await editLimit(
              context,
              widget.device,
              app,
              widget.api,
              remote: widget.remote,
            );
            if (next != null && mounted) {
              widget.onDevice?.call(next);
              await widget.refresh();
            }
          },
        ),
    ], onRefresh: widget.refresh);
  }
}
