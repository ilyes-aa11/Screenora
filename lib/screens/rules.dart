import 'package:flutter/material.dart';

import '../api.dart';
import '../colors.dart';
import '../widgets/ui.dart';
import 'dashboard.dart';

const weekdays = [1, 2, 3, 4, 5];
const allDays = [1, 2, 3, 4, 5, 6, 7];
const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class DayPicker extends StatelessWidget {
  const DayPicker(this.days, this.change, {super.key});
  final List<int> days;
  final ValueChanged<List<int>> change;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: 8,
        children: [
          TextButton(
            onPressed: () => change(allDays),
            child: const Text('Every Day'),
          ),
          TextButton(
            onPressed: () => change(weekdays),
            child: const Text('Weekdays'),
          ),
          TextButton(
            onPressed: () => change([6, 7]),
            child: const Text('Weekends'),
          ),
        ],
      ),
      Wrap(
        spacing: 6,
        children: [
          for (final i in allDays)
            FilterChip(
              label: Text(dayNames[i - 1]),
              selected: days.contains(i),
              onSelected: (selected) => change(
                selected
                    ? [...days, i]
                    : days.where((day) => day != i).toList(),
              ),
            ),
        ],
      ),
    ],
  );
}

Future<Json?> editLimit(
  BuildContext context,
  Json device,
  Json app,
  Api api, {
  bool remote = false,
}) => Navigator.push<Json>(
  context,
  MaterialPageRoute(
    builder: (_) => LimitEditor(device, app, api, remote: remote),
  ),
);

class LimitEditor extends StatefulWidget {
  const LimitEditor(
    this.device,
    this.app,
    this.api, {
    this.remote = false,
    super.key,
  });
  final Json device;
  final Json app;
  final Api api;
  final bool remote;

  @override
  State<LimitEditor> createState() => _LimitEditorState();
}

class _LimitEditorState extends State<LimitEditor> {
  late final Json? previous =
      widget.device['policy']['limits'][widget.app['id']] as Json?;
  late final minutes = TextEditingController(
    text: (previous?['minutes'] ?? 60).toString(),
  );
  late List<int> days = previous == null ? allDays : numbers(previous!['days']);
  late bool lock = previous?['lock'] as bool? ?? true;
  late bool warning = previous?['warning'] as bool? ?? true;
  late bool blocked = previous?['blocked'] as bool? ?? false;
  bool busy = false;

  @override
  void dispose() {
    minutes.dispose();
    super.dispose();
  }

  Future<void> save({bool remove = false}) async {
    if (busy) return;
    final value = int.tryParse(minutes.text);
    if (!remove &&
        (value == null || value < 0 || value > 1440 || days.isEmpty)) {
      showError(
        context,
        const ApiError('Enter 0–1440 minutes and select at least one day.'),
      );
      return;
    }
    setState(() => busy = true);
    try {
      final result = await widget.api.request(
        remove ? 'DELETE' : 'PUT',
        devicePath(widget.device, 'limits/${widget.app['id']}'),
        remove
            ? null
            : {
                'minutes': value,
                'days': days,
                'lock': lock,
                'warning': warning,
                'blocked': blocked,
              },
      );
      if (!widget.remote) await widget.api.cache(result);
      if (mounted) Navigator.pop(context, result);
    } catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.remote ? 'Edit App Limit' : 'App Usage Limit'),
      actions: [
        TextButton(
          onPressed: busy ? null : save,
          child: const Text('Save Rule'),
        ),
      ],
    ),
    body: SafeArea(
      child: PageList([
        Heading(
          widget.remote
              ? 'Edit Limit · ${widget.app['name']}'
              : 'App Usage Limit',
          widget.remote
              ? '${widget.device['name']} · Remote policy'
              : 'Configure gentle boundaries',
        ),
        AppRow(widget.app, previous),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daily Allowance',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: minutes,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Minutes per selected day',
                  suffixText: 'min',
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 7,
                children: [
                  for (final amount in [30, 45, 60, 90, 120])
                    ActionChip(
                      label: Text(span(amount)),
                      onPressed: () => setState(() => minutes.text = '$amount'),
                    ),
                ],
              ),
            ],
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Schedule Recurrence',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              DayPicker(days, (value) => setState(() => days = value)),
            ],
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enforcement & Mindful Safeguards',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Lock app when limit is reached'),
                value: lock,
                onChanged: (value) => setState(() => lock = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('5-minute warning'),
                value: warning,
                onChanged: (value) => setState(() => warning = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Permanently block app'),
                value: blocked,
                onChanged: (value) => setState(() => blocked = value),
              ),
            ],
          ),
        ),
        FilledButton.icon(
          onPressed: busy ? null : save,
          icon: const Icon(Icons.shield_outlined),
          label: Text(
            widget.remote ? 'Save Rule to Child Device' : 'Save & Apply Rule',
          ),
        ),
        if (previous != null)
          TextButton(
            onPressed: busy
                ? null
                : () async {
                    if (await confirm(
                          context,
                          'Remove this app limit?',
                          'Remove',
                        ) &&
                        mounted) {
                      await save(remove: true);
                    }
                  },
            child: const Text(
              'Remove Limit Rule',
              style: TextStyle(color: coral),
            ),
          ),
      ]),
    ),
  );
}

bool windowActive(Json rule, Json report) {
  if (rule['enabled'] != true) return false;
  final days = numbers(rule['days']);
  final weekday = report['weekday'] as int;
  final minute = report['minute'] as int;
  final start = rule['start'] as int;
  final end = rule['end'] as int;
  if (start < end) {
    return days.contains(weekday) && minute >= start && minute < end;
  }
  return (days.contains(weekday) && minute >= start) ||
      (days.contains(weekday == 1 ? 7 : weekday - 1) && minute < end);
}

String clock(int value) =>
    '${(value ~/ 60).toString().padLeft(2, '0')}:${(value % 60).toString().padLeft(2, '0')}';

class ScheduleList extends StatelessWidget {
  const ScheduleList(
    this.device,
    this.api,
    this.refresh, {
    this.remote = false,
    super.key,
  });
  final Json device;
  final Api api;
  final Future<void> Function() refresh;
  final bool remote;

  Future<void> editor(BuildContext context, [Json? rule]) async {
    final result = await Navigator.push<Json>(
      context,
      MaterialPageRoute(
        builder: (_) => WindowEditor(device, api, rule: rule, remote: remote),
      ),
    );
    if (result != null) await refresh();
  }

  Future<void> toggle(BuildContext context, Json rule, bool value) async {
    try {
      final next = await api.request(
        'PUT',
        devicePath(device, 'windows/${rule['id']}'),
        {...rule, 'enabled': value},
      );
      if (!remote) await api.cache(next);
      await refresh();
    } catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final windows = objects(device['policy']['windows']);
    return PageList([
      const Heading(
        'Scheduled Blackouts',
        'Restrict selected apps during scheduled hours',
      ),
      FilledButton.icon(
        onPressed: () => editor(context),
        icon: const Icon(Icons.add),
        label: const Text('New Window'),
      ),
      Panel(
        child: const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.shield_moon_outlined, color: mint),
          title: Text('Automatic App Restrictions'),
          subtitle: Text(
            'During a blackout, selected apps are paused regardless of their remaining allowance.',
          ),
        ),
      ),
      Text(
        'Active Schedules · ${windows.where((rule) => rule['enabled'] == true).length}',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      if (windows.isEmpty)
        const Panel(child: Text('No scheduled windows yet.')),
      for (final rule in windows)
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(rule['name'] as String),
                subtitle: Text(
                  '${clock(rule['start'] as int)} – ${clock(rule['end'] as int)}',
                ),
                value: rule['enabled'] as bool,
                onChanged: (value) => toggle(context, rule, value),
              ),
              if (windowActive(rule, device['report'] as Json))
                const Text('Enforcing now', style: TextStyle(color: mint)),
              Wrap(
                spacing: 6,
                children: [
                  for (final i in allDays)
                    Chip(
                      label: Text(dayNames[i - 1]),
                      backgroundColor: numbers(rule['days']).contains(i)
                          ? const Color(0xff174c42)
                          : raised,
                    ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${(rule['apps'] as List).length} target apps',
                      style: const TextStyle(color: muted),
                    ),
                  ),
                  TextButton(
                    onPressed: () => editor(context, rule),
                    child: const Text('Edit Window'),
                  ),
                ],
              ),
            ],
          ),
        ),
    ], onRefresh: refresh);
  }
}

class WindowEditor extends StatefulWidget {
  const WindowEditor(
    this.device,
    this.api, {
    this.rule,
    this.remote = false,
    super.key,
  });
  final Json device;
  final Api api;
  final Json? rule;
  final bool remote;

  @override
  State<WindowEditor> createState() => _WindowEditorState();
}

class _WindowEditorState extends State<WindowEditor> {
  late final name = TextEditingController(
    text: widget.rule?['name'] as String?,
  );
  late int start = widget.rule?['start'] as int? ?? 540;
  late int end = widget.rule?['end'] as int? ?? 750;
  late List<int> days = widget.rule == null
      ? weekdays
      : numbers(widget.rule!['days']);
  late final apps = (widget.rule?['apps'] as List? ?? [])
      .cast<String>()
      .toSet();
  late bool strict = widget.rule?['strict'] as bool? ?? false;
  late bool warning = widget.rule?['warning'] as bool? ?? true;
  String search = '';
  bool busy = false;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> pickTime(bool from) async {
    final initial = from ? start : end;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    if (mounted && time != null) {
      setState(() {
        final minute = time.hour * 60 + time.minute;
        if (from) {
          start = minute;
        } else {
          end = minute;
        }
      });
    }
  }

  Future<void> save({bool remove = false}) async {
    if (busy) return;
    if (!remove &&
        (name.text.trim().isEmpty ||
            start == end ||
            days.isEmpty ||
            apps.isEmpty)) {
      showError(
        context,
        const ApiError(
          'Enter a label, two distinct times, recurrence days and at least one app.',
        ),
      );
      return;
    }
    final rule = widget.rule;
    setState(() => busy = true);
    try {
      final result = await widget.api.request(
        remove
            ? 'DELETE'
            : rule == null
            ? 'POST'
            : 'PUT',
        devicePath(
          widget.device,
          rule == null ? 'windows' : 'windows/${rule['id']}',
        ),
        remove
            ? null
            : {
                'name': name.text.trim(),
                'start': start,
                'end': end,
                'days': days,
                'apps': apps.toList(),
                'enabled': rule?['enabled'] ?? true,
                'strict': strict,
                'warning': warning,
              },
      );
      if (!widget.remote) await widget.api.cache(result);
      if (mounted) Navigator.pop(context, result);
    } catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final matching = objects(widget.device['report']['apps'])
        .where((app) => (app['name'] as String).toLowerCase().contains(search));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scheduled Window'),
        actions: [
          TextButton(onPressed: busy ? null : save, child: const Text('Save')),
        ],
      ),
      body: SafeArea(
        child: PageList([
          Heading(
            widget.rule == null
                ? 'New Scheduled Window'
                : 'Edit Scheduled Window',
            'Choose when your selected apps are paused',
          ),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: name,
                  maxLength: 60,
                  decoration: const InputDecoration(
                    labelText: 'Window Label',
                    hintText: 'E.g. Study Session',
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final preset in [
                      'Morning Deep Work',
                      'Family Dinner',
                      'Sleep Shield',
                      'Study Session',
                    ])
                      ActionChip(
                        label: Text(preset),
                        onPressed: () => name.text = preset,
                      ),
                  ],
                ),
              ],
            ),
          ),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active Interval',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => pickTime(true),
                        child: Text('Starts · ${clock(start)}'),
                      ),
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: () => pickTime(false),
                        child: Text('Ends · ${clock(end)}'),
                      ),
                    ),
                  ],
                ),
                if (end < start)
                  const Text(
                    'Ends the following day',
                    style: TextStyle(color: muted),
                  ),
              ],
            ),
          ),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recurrence Rhythm',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                DayPicker(days, (value) => setState(() => days = value)),
              ],
            ),
          ),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Restricted Applications · ${apps.length}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (value) =>
                      setState(() => search = value.toLowerCase().trim()),
                  decoration: const InputDecoration(
                    labelText: 'Search installed apps',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 8),
                if (matching.isEmpty)
                  const Text(
                    'No matching applications.',
                    style: TextStyle(color: muted),
                  ),
                SizedBox(
                  height: 220,
                  child: ListView(
                    children: [
                      for (final app in matching)
                        CheckboxListTile(
                          title: Text(app['name'] as String),
                          value: apps.contains(app['id']),
                          onChanged: (value) => setState(() {
                            if (value == true) {
                              apps.add(app['id'] as String);
                            } else {
                              apps.remove(app['id']);
                            }
                          }),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Safeguard Controls',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Strict Enforcement'),
                  subtitle: const Text(
                    'Prevents edits while the window is active',
                  ),
                  value: strict,
                  onChanged: (value) => setState(() => strict = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('5-Minute Gentle Pre-Warning'),
                  value: warning,
                  onChanged: (value) => setState(() => warning = value),
                ),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: busy ? null : save,
            icon: const Icon(Icons.calendar_month),
            label: Text(
              widget.rule == null
                  ? 'Create Scheduled Window'
                  : 'Save Scheduled Window',
            ),
          ),
          if (widget.rule != null)
            TextButton(
              onPressed: busy
                  ? null
                  : () async {
                      if (await confirm(
                            context,
                            'Delete this scheduled window?',
                            'Delete',
                          ) &&
                          mounted) {
                        await save(remove: true);
                      }
                    },
              child: const Text(
                'Delete Window',
                style: TextStyle(color: coral),
              ),
            ),
        ]),
      ),
    );
  }
}
