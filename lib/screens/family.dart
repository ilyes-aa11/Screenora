import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../api.dart';
import '../colors.dart';
import '../widgets/ui.dart';
import 'dashboard.dart';
import 'rules.dart';

bool online(Json device) {
  final seen = device['seen'] as int?;
  return seen != null && DateTime.now().millisecondsSinceEpoch - seen < 45000;
}

String shieldStatus(Json device) {
  if (device['seen'] == null) return 'Waiting for first sync';
  if (!online(device)) return 'Offline';
  return device['report']['guard'] == true
      ? 'Online · Guard enabled'
      : 'Online · Guard disabled';
}

class Family extends StatelessWidget {
  const Family(this.devices, this.api, this.refresh, {super.key});
  final List<Json> devices;
  final Api api;
  final Future<void> Function() refresh;

  Future<void> pause(BuildContext context, bool value) async {
    try {
      await api.request('PUT', '/family/pause', {'paused': value});
      await refresh();
    } catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final paused =
        devices.isNotEmpty &&
        devices.every((device) => device['policy']['paused'] == true);
    final active = devices.where(online).length;
    final unguarded = devices
        .where((device) => !online(device) || device['report']['guard'] != true)
        .length;
    return PageList([
      Heading('Family Devices', '${devices.length} linked · $active online'),
      FilledButton.icon(
        onPressed: () async {
          await Navigator.push<void>(
            context,
            MaterialPageRoute(builder: (_) => LinkDevice(api)),
          );
          await refresh();
        },
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Add Child'),
      ),
      Row(
        children: [
          Expanded(child: _FamilyStat('${devices.length}', 'Linked', mint)),
          const SizedBox(width: 8),
          Expanded(child: _FamilyStat('$unguarded', 'Needs attention', amber)),
          const SizedBox(width: 8),
          Expanded(child: _FamilyStat('$active', 'Online', violet)),
        ],
      ),
      Panel(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.lock_clock_outlined, color: coral),
          title: const Text('Emergency Master Pause'),
          subtitle: const Text(
            'Pause tracked apps on all linked devices when they sync',
          ),
          trailing: Switch(
            value: paused,
            onChanged: devices.isEmpty
                ? null
                : (value) => pause(context, value),
          ),
        ),
      ),
      Text('Children Profiles', style: Theme.of(context).textTheme.titleLarge),
      if (devices.isEmpty)
        const Panel(
          child: Text(
            'No linked devices yet. Add a child to generate a pairing code.',
          ),
        ),
      for (final device in devices)
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: raised,
                  child: Icon(Icons.person_outline, color: violet),
                ),
                title: Text(device['name'] as String),
                subtitle: Text(shieldStatus(device)),
                trailing: device['policy']['paused'] == true
                    ? const Icon(Icons.pause_circle, color: coral)
                    : null,
              ),
              Text(
                '${span(usedMinutes(device))} used · ${quotaMinutes(device) == 0 ? 'No daily limit' : '${span(quotaMinutes(device))} allowance'}',
              ),
              if (device['extension']?['status'] == 'pending' &&
                  device['extension']['date'] == device['report']['date'])
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                    '15-minute extension requested',
                    style: TextStyle(color: amber),
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: () async {
                        await Navigator.push<void>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChildDetail(device, api),
                          ),
                        );
                        await refresh();
                      },
                      child: const Text('Manage Device'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () async {
                      try {
                        await api.request('PUT', devicePath(device, 'pause'), {
                          'paused': device['policy']['paused'] != true,
                        });
                        await refresh();
                      } catch (error) {
                        if (context.mounted) showError(context, error);
                      }
                    },
                    child: Text(
                      device['policy']['paused'] == true
                          ? 'Resume'
                          : 'Pause Apps',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
    ], onRefresh: refresh);
  }
}

class _FamilyStat extends StatelessWidget {
  const _FamilyStat(this.number, this.label, this.color);
  final String number;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          number,
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(label, style: const TextStyle(color: muted, fontSize: 11)),
      ],
    ),
  );
}

class LinkDevice extends StatefulWidget {
  const LinkDevice(this.api, {super.key});
  final Api api;

  @override
  State<LinkDevice> createState() => _LinkDeviceState();
}

class _LinkDeviceState extends State<LinkDevice> {
  final name = TextEditingController();
  String? code;
  bool busy = false;
  int mode = 0;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> generate() async {
    setState(() => busy = true);
    try {
      final data = await widget.api.request('POST', '/invite', {
        'name': name.text.trim(),
      });
      if (mounted) setState(() => code = data['code'] as String);
    } catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Link Child Account')),
    body: SafeArea(
      child: PageList([
        ModePicker(
          labels: const ['Scan QR Code', 'Family Link Code'],
          icons: const [Icons.qr_code, Icons.pin_outlined],
          value: mode,
          onChanged: (value) => setState(() => mode = value),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Child Profile Details',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: name,
                maxLength: 60,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Child’s Name',
                  hintText: 'E.g. Oliver',
                ),
              ),
              FilledButton.icon(
                onPressed: busy ? null : generate,
                icon: const Icon(Icons.link),
                label: Text(
                  code == null ? 'Generate Device Link' : 'Generate New Link',
                ),
              ),
            ],
          ),
        ),
        if (code case final value?)
          Panel(
            child: Column(
              children: [
                Text(
                  mode == 0
                      ? 'On the child’s device, select Child and scan this code.'
                      : 'On the child’s device, select Child and enter this code.',
                  textAlign: TextAlign.center,
                ),
                if (mode == 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    child: QrImageView(
                      data: 'SCREENORA:$value',
                      size: 192,
                      backgroundColor: Colors.white,
                      semanticsLabel: 'Screenora pairing QR code',
                    ),
                  ),
                ListTile(
                  title: SelectableText(
                    value,
                    style: const TextStyle(
                      color: mint,
                      fontSize: 24,
                      letterSpacing: 3,
                    ),
                  ),
                  trailing: IconButton(
                    tooltip: 'Copy pairing code',
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: value));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Pairing code copied')),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy),
                  ),
                ),
                TextButton.icon(
                  onPressed: () =>
                      Api.device.invokeMethod<void>('shareCode', value),
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Share Pairing Code'),
                ),
                const Text(
                  'This code can be used once and expires 10 minutes after creation.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted),
                ),
              ],
            ),
          ),
      ]),
    ),
  );
}

class ChildDetail extends StatefulWidget {
  const ChildDetail(this.initial, this.api, {super.key});
  final Json initial;
  final Api api;

  @override
  State<ChildDetail> createState() => _ChildDetailState();
}

class _ChildDetailState extends State<ChildDetail> {
  late Json device = widget.initial;
  int tab = 0;
  bool busy = false;

  Future<void> refresh() async {
    try {
      final data = await widget.api.request('GET', '/family');
      final current = objects(data['devices'])
          .where((child) => child['id'] == device['id'])
          .firstOrNull;
      if (!mounted) return;
      if (current == null) {
        Navigator.pop(context);
      } else {
        setState(() => device = current);
      }
    } catch (error) {
      if (mounted) showError(context, error);
    }
  }

  Future<void> update(String operation, Json body) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final current = await widget.api.request(
        'PUT',
        devicePath(device, operation),
        body,
      );
      if (mounted) setState(() => device = current);
    } catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> unlink() async {
    final password = await showDialog<String>(
      context: context,
      builder: (context) => const _UnlinkDialog(),
    );
    if (!mounted || password == null) return;
    setState(() => busy = true);
    try {
      await widget.api.request('DELETE', devicePath(device, 'link'), {
        'password': password,
      });
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = device['report'] as Json;
    final paused = device['policy']['paused'] == true;
    final extension = device['extension'] as Json?;
    final pending =
        extension?['status'] == 'pending' &&
        extension?['date'] == report['date'];
    final requestedApp = installedApps(device)
        .where((app) => app['id'] == extension?['app'])
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Child Detail'),
        actions: [
          IconButton(
            tooltip: 'Refresh child device',
            onPressed: refresh,
            icon: const Icon(Icons.sync),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
              child: ModePicker(
                labels: const ['App Limits', 'Blackouts', 'Guards'],
                icons: const [
                  Icons.apps,
                  Icons.calendar_month,
                  Icons.shield_outlined,
                ],
                value: tab,
                onChanged: (value) => setState(() => tab = value),
              ),
            ),
            Expanded(
              child: switch (tab) {
                1 => ScheduleList(device, widget.api, refresh, remote: true),
                2 => PageList([
                  Heading(device['name'] as String, shieldStatus(device)),
                  Panel(
                    child: Column(
                      children: [
                        ListTile(
                          title: const Text('Usage Access'),
                          trailing: Icon(
                            report['usage'] == true
                                ? Icons.check_circle
                                : Icons.info_outline,
                            color: report['usage'] == true ? mint : amber,
                          ),
                        ),
                        ListTile(
                          title: const Text('Screenora Guard'),
                          trailing: Icon(
                            report['guard'] == true
                                ? Icons.check_circle
                                : Icons.info_outline,
                            color: report['guard'] == true ? mint : amber,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: busy ? null : unlink,
                    icon: const Icon(Icons.link_off, color: coral),
                    label: const Text(
                      'Unlink Child Device',
                      style: TextStyle(color: coral),
                    ),
                  ),
                ], onRefresh: refresh),
                _ => Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
                      child: Panel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Heading(
                              device['name'] as String,
                              shieldStatus(device),
                            ),
                            Text(
                              '${span(usedMinutes(device))} used today',
                              style: const TextStyle(color: amber),
                            ),
                            Wrap(
                              spacing: 8,
                              children: [
                                OutlinedButton(
                                  onPressed: busy
                                      ? null
                                      : () => update('pause', {
                                          'paused': !paused,
                                        }),
                                  child: Text(
                                    paused ? 'Resume Apps' : 'Pause Apps',
                                  ),
                                ),
                                OutlinedButton(
                                  onPressed: busy
                                      ? null
                                      : () => update('bonus', {}),
                                  child: const Text('+15m Bonus'),
                                ),
                              ],
                            ),
                            if (pending) ...[
                              Text(
                                requestedApp == null
                                    ? '15-minute screen time extension requested'
                                    : '15-minute extension requested for ${requestedApp['name']}',
                                style: const TextStyle(color: amber),
                              ),
                              Wrap(
                                spacing: 8,
                                children: [
                                  TextButton(
                                    onPressed: busy
                                        ? null
                                        : () => update('extension', {
                                            'approved': false,
                                          }),
                                    child: const Text('Decline'),
                                  ),
                                  TextButton(
                                    onPressed: busy
                                        ? null
                                        : () => update('extension', {
                                            'approved': true,
                                          }),
                                    child: const Text('Approve'),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Catalog(
                        device,
                        widget.api,
                        refresh,
                        remote: true,
                        onDevice: (value) => setState(() => device = value),
                      ),
                    ),
                  ],
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _UnlinkDialog extends StatefulWidget {
  const _UnlinkDialog();

  @override
  State<_UnlinkDialog> createState() => _UnlinkDialogState();
}

class _UnlinkDialogState extends State<_UnlinkDialog> {
  final password = TextEditingController();

  @override
  void dispose() {
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Unlink Child Device'),
    content: TextField(
      controller: password,
      obscureText: true,
      decoration: const InputDecoration(labelText: 'Parent password'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, password.text),
        child: const Text('Unlink'),
      ),
    ],
  );
}

class ChildHome extends StatelessWidget {
  const ChildHome(this.device, this.api, this.refresh, {super.key});
  final Json device;
  final Api api;
  final Future<void> Function() refresh;

  Future<void> ask(BuildContext context, [Json? app]) async {
    try {
      await api.request('POST', devicePath(device, 'extension'), {
        'app': app?['id'],
      });
      await refresh();
    } catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = device['report'] as Json;
    final policy = device['policy'] as Json;
    final extension = device['extension'] as Json?;
    final request = extension != null && extension['date'] == report['date']
        ? (extension['status'] as String?)
        : null;
    return PageList([
      Heading(
        device['name'] as String,
        policy['paused'] == true
            ? 'Tracked apps paused by your parent'
            : 'Family screen time',
      ),
      if (report['guard'] != true || report['usage'] != true)
        PermissionCard(report),
      ScreenMeter(usedMinutes(device), quotaMinutes(device), childMode: true),
      if (request != null)
        Panel(child: Text('15-minute extension · $request'))
      else
        OutlinedButton.icon(
          icon: const Icon(Icons.more_time),
          label: const Text('Ask for 15 more minutes'),
          onPressed: () => ask(context),
        ),
      Text(
        'Daily App Allowances',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      for (final app in installedApps(device))
        if (policy['limits'][app['id']] is Json)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppRow(
                app,
                effectiveLimit(device, app),
                weekday: report['weekday'] as int,
              ),
              if (request == null &&
                  policy['limits'][app['id']]['blocked'] != true)
                TextButton(
                  onPressed: () => ask(context, app),
                  child: Text('Request +15m for ${app['name']}'),
                ),
            ],
          ),
      for (final rule in objects(policy['windows']))
        if (rule['enabled'] == true)
          Panel(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.shield_moon_outlined, color: violet),
              title: Text(rule['name'] as String),
              subtitle: Text(
                '${clock(rule['start'] as int)} – ${clock(rule['end'] as int)}',
              ),
              trailing: windowActive(rule, report)
                  ? const Text('Active')
                  : null,
            ),
          ),
    ], onRefresh: refresh);
  }
}
