import 'dart:async';

import 'package:flutter/material.dart';

import '../../auth/presentation/login_controller.dart';
import '../../shared/app_theme.dart';
import '../../shared/widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.auth});

  final LoginController auth;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _tab = 0;
  bool _approved = false;
  bool _brandApproved = false;
  DateTime? _focusEnd;
  Timer? _timer;
  int _seconds = 45 * 60;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleFocus() {
    if (_timer != null) {
      _timer?.cancel();
      setState(() => _timer = null);
      return;
    }
    if (_seconds == 0) _seconds = 45 * 60;
    _focusEnd = DateTime.now().add(Duration(seconds: _seconds));
    setState(
      () => _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick()),
    );
  }

  void _tick() {
    final end = _focusEnd;
    if (end == null) return;
    setState(() {
      _seconds = (end.difference(DateTime.now()).inMilliseconds / 1000)
          .ceil()
          .clamp(0, 45 * 60);
      if (_seconds == 0) {
        _timer?.cancel();
        _timer = null;
      }
    });
  }

  void _resetFocus() {
    _timer?.cancel();
    setState(() {
      _timer = null;
      _seconds = 45 * 60;
    });
  }

  void _reviewInvoice() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Invoice #1042'),
      content: const Text(
        'Q4 Brand Retainer\n\n'
        'Brand strategy and design services\n'
        'Total: \$2,400.00\nDue: Today\n\n'
        'Local preview. No payment will be made.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    ),
  );

  int get _pending => 2 - (_approved ? 1 : 0) - (_brandApproved ? 1 : 0);

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _DashboardHeader(
                auth: widget.auth,
                onAccount: () => setState(() => _tab = 3),
              ),
              const SizedBox(height: 24),
              if (_tab == 0) ...[
                _FocusCard(
                  seconds: _seconds,
                  running: _timer != null,
                  onToggle: _toggleFocus,
                  onReset: _resetFocus,
                ),
                const SizedBox(height: 16),
                _KpiRow(pending: _pending),
                const SizedBox(height: 24),
                const _SectionTitle('Priority queue', detail: '3 items'),
                const SizedBox(height: 12),
                _InvoiceCard(
                  approved: _approved,
                  onApprove: () => setState(() => _approved = true),
                  onReview: _reviewInvoice,
                ),
                const SizedBox(height: 12),
                const _ProjectTile(project: StudioProject.kestrel),
                const SizedBox(height: 12),
                const _ProjectTile(project: StudioProject.northstar),
              ],
              if (_tab == 1) const _ProjectsView(),
              if (_tab == 2) ...[
                _SectionTitle('Approvals', detail: '$_pending pending'),
                const SizedBox(height: 16),
                _InvoiceCard(
                  approved: _approved,
                  onApprove: () => setState(() => _approved = true),
                  onReview: _reviewInvoice,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kestrel brand direction',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Final visual direction ready for sign-off.',
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _brandApproved
                              ? null
                              : () => setState(() => _brandApproved = true),
                          icon: const Icon(Icons.check, size: 18),
                          label: Text(
                            _brandApproved ? 'Approved' : 'Approve direction',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (_tab == 3) _AccountView(auth: widget.auth),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (index) => setState(() => _tab = index),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.today_outlined), label: 'Today'),
        NavigationDestination(
          icon: Icon(Icons.folder_outlined),
          label: 'Projects',
        ),
        NavigationDestination(icon: Icon(Icons.task_alt), label: 'Approvals'),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          label: 'Settings',
        ),
      ],
    ),
  );
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.auth, required this.onAccount});

  final LoginController auth;
  final VoidCallback onAccount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(_dateLabel(), style: theme.textTheme.bodySmall),
            ),
            Semantics(
              label: 'Authenticated session',
              child: Icon(
                Icons.verified_user_outlined,
                color: theme.extension<StudioColors>()?.success,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            IconButton.filled(
              tooltip: 'Account and sign out',
              onPressed: onAccount,
              icon: Text(
                'ML',
                style: TextStyle(color: theme.colorScheme.onPrimary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Good morning, ${auth.session?.name ?? 'Maya'}',
          style: theme.textTheme.headlineMedium,
        ),
      ],
    );
  }

  String _dateLabel() {
    final now = DateTime.now();
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }
}

class _FocusCard extends StatelessWidget {
  const _FocusCard({
    required this.seconds,
    required this.running,
    required this.onToggle,
    required this.onReset,
  });

  final int seconds;
  final bool running;
  final VoidCallback onToggle;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainder = (seconds % 60).toString().padLeft(2, '0');
    final label = running
        ? 'Pause $minutes:$remainder'
        : seconds == 2700
        ? 'Start focus'
        : 'Resume $minutes:$remainder';
    return Card(
      color: const Color(0xFF0037B0),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: DefaultTextStyle(
          style: const TextStyle(fontFamily: 'Geist', color: Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 16,
                runSpacing: 8,
                children: [Text('Weekly billable target'), Text('88%')],
              ),
              const SizedBox(height: 18),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 8,
                children: [
                  Text(
                    '32.5 hrs',
                    style: Theme.of(context).textTheme.headlineLarge
                        ?.copyWith(color: Colors.white),
                  ),
                  const Text('of 37.0 hrs'),
                ],
              ),
              const SizedBox(height: 18),
              const LinearProgressIndicator(
                value: .88,
                minHeight: 8,
                color: Colors.white,
                backgroundColor: Color(0xFF1D4ED8),
                borderRadius: BorderRadius.all(Radius.circular(8)),
                semanticsLabel: 'Weekly billable target',
                semanticsValue: '88',
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  const Text('Next block: 10:30 AM'),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF0037B0),
                    ),
                    onPressed: onToggle,
                    icon: Icon(
                      running ? Icons.pause : Icons.play_arrow,
                      size: 20,
                    ),
                    label: Text(label),
                  ),
                  if (running || seconds != 2700)
                    IconButton(
                      tooltip: 'Reset focus timer',
                      onPressed: onReset,
                      icon: const Icon(Icons.restart_alt, color: Colors.white),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KpiRow extends StatelessWidget {
  const _KpiRow({required this.pending});

  final int pending;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<StudioColors>();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: MetricTile(
            label: 'Active projects',
            value: '4',
            detail: 'On track',
            detailColor: colors?.success,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: MetricTile(
            label: 'Pending sign-off',
            value: '$pending',
            detail: pending == 0 ? 'All caught up' : 'Due today',
            detailColor: colors?.warning,
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.detail});

  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 16,
    runSpacing: 8,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleLarge),
      if (detail case final text?)
        Text(text, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({
    required this.approved,
    required this.onApprove,
    required this.onReview,
  });

  final bool approved;
  final VoidCallback onApprove;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Q4 Brand Retainer',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                approved ? 'Approved' : 'Pending',
                style: TextStyle(
                  color: approved
                      ? Theme.of(context).extension<StudioColors>()?.success
                      : Theme.of(context).extension<StudioColors>()?.warning,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Invoice #1042 - \$2,400 - Due today'),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: approved ? null : onApprove,
                icon: Icon(approved ? Icons.check : Icons.done, size: 18),
                label: Text(approved ? 'Approved' : 'Approve invoice'),
              ),
              TextButton.icon(
                onPressed: onReview,
                icon: const Icon(Icons.description_outlined, size: 18),
                label: const Text('Review invoice'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

enum StudioProject {
  kestrel(
    'Kestrel Design System',
    'Updated 2h ago - 3 tasks left',
    Icons.layers_outlined,
    ['Design tokens', 'Component audit', 'Handoff'],
  ),
  northstar(
    'Northstar Mobile Audit',
    'Client sync today - 2:00 PM',
    Icons.event_outlined,
    ['Accessibility review', 'Client sync'],
  ),
  atlas('Atlas Website', 'Discovery - 5 tasks left', Icons.language_outlined, [
    'Discovery',
    'Sitemap',
    'Wireframes',
  ]),
  fieldwork(
    'Fieldwork Identity',
    'Concepts - On track',
    Icons.palette_outlined,
    ['Moodboard', 'Visual concepts'],
  );

  const StudioProject(this.title, this.subtitle, this.icon, this.tasks);

  final String title;
  final String subtitle;
  final IconData icon;
  final List<String> tasks;
}

class _ProjectTile extends StatelessWidget {
  const _ProjectTile({required this.project});

  final StudioProject project;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      leading: Icon(project.icon, color: Theme.of(context).colorScheme.primary),
      title: Text(project.title),
      subtitle: Text(project.subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(project.title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: project.tasks
                .map(
                  (task) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(task),
                  ),
                )
                .toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ProjectsView extends StatelessWidget {
  const _ProjectsView();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _SectionTitle('Projects', detail: '4 active'),
      const SizedBox(height: 16),
      ...StudioProject.values.map(
        (project) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _ProjectTile(project: project),
        ),
      ),
    ],
  );
}

class _AccountView extends StatelessWidget {
  const _AccountView({required this.auth});

  final LoginController auth;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: auth,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle('Account'),
        const SizedBox(height: 20),
        Text(
          auth.session?.email ?? '',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.verified_user_outlined),
          title: Text('Session secured'),
          subtitle: Text('Token saved in device secure storage'),
        ),
        const SizedBox(height: 12),
        if (auth.error case final message?) ...[
          ErrorNotice(message),
          const SizedBox(height: 16),
        ],
        OutlinedButton.icon(
          onPressed: auth.loading ? null : auth.logout,
          icon: const Icon(Icons.logout),
          label: Text(auth.loading ? 'Signing out...' : 'Sign out'),
        ),
        const SizedBox(height: 24),
        Text(
          'Moden 2.4 - Local demo',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}
