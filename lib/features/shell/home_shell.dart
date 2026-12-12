import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/providers/store_provider.dart';
import '../dashboard/dashboard_screen.dart';
import '../devotees/devotees_screen.dart';
import '../inventory/inventory_screen.dart';
import '../issuance/issuance_screen.dart';
import '../reports/reports_screen.dart';
import '../settlement/settlement_screen.dart';
import '../users/users_screen.dart';

enum Dest { dashboard, inventory, devotees, issuance, settlement, reports, users }

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  Dest _dest = Dest.dashboard;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(storeProvider.select((data) => data.session));
    if (session == null) return const SizedBox.shrink();
    final isAdmin = session.role == UserRole.admin;
    final phoneDests = const [
      Dest.dashboard,
      Dest.inventory,
      Dest.issuance,
      Dest.settlement,
      Dest.devotees,
    ];
    final wideDests = [
      ...phoneDests,
      if (isAdmin) Dest.reports,
      if (isAdmin) Dest.users,
    ];
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final dest = (wide
                ? wideDests
                : [...phoneDests, if (isAdmin) Dest.reports, if (isAdmin) Dest.users])
            .contains(_dest)
        ? _dest
        : Dest.dashboard;

    final body = switch (dest) {
      Dest.dashboard => DashboardScreen(onOpen: _open),
      Dest.inventory => const InventoryScreen(),
      Dest.devotees => const DevoteesScreen(),
      Dest.issuance => const IssuanceScreen(),
      Dest.settlement => const SettlementScreen(),
      Dest.reports => const ReportsScreen(),
      Dest.users => const UsersScreen(),
    };

    final colors = context.jColors;

    return Scaffold(
      appBar: AppBar(
        title: Text(_label(dest)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: colors.border),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: StatusBadge(
              label: isAdmin ? 'Admin' : 'Coordinator',
              tone: isAdmin ? BadgeTone.info : BadgeTone.neutral,
            ),
          ),
          if (!wide && isAdmin) ...[
            IconButton(
              tooltip: 'Reports',
              onPressed: () => _open(Dest.reports),
              icon: Icon(
                dest == Dest.reports ? Icons.insights : Icons.insights_outlined,
              ),
            ),
            IconButton(
              tooltip: 'User access',
              onPressed: () => _open(Dest.users),
              icon: Icon(
                dest == Dest.users
                    ? Icons.manage_accounts
                    : Icons.manage_accounts_outlined,
              ),
            ),
          ],
          IconButton(
            tooltip: 'Sync with server',
            onPressed: () async {
              try {
                await ref.read(storeProvider.notifier).refreshFromServer();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$e')),
                  );
                }
              }
            },
            icon: const Icon(Icons.sync_rounded),
          ),
          IconButton(
            tooltip: 'Sign out ${session.name}',
            onPressed: () => ref.read(authRepositoryProvider).logout(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: wideDests.indexOf(dest),
                  onDestinationSelected: (index) =>
                      setState(() => _dest = wideDests[index]),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final item in wideDests)
                      NavigationRailDestination(
                        icon: Icon(_icon(item)),
                        selectedIcon: Icon(_selectedIcon(item)),
                        label: Text(_label(item)),
                      ),
                  ],
                ),
                VerticalDivider(width: 1, color: colors.border),
                Expanded(child: body),
              ],
            )
          : body,
      bottomNavigationBar: wide
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.border)),
              ),
              child: NavigationBar(
                selectedIndex:
                    phoneDests.contains(dest) ? phoneDests.indexOf(dest) : 0,
                onDestinationSelected: (index) =>
                    setState(() => _dest = phoneDests[index]),
                destinations: [
                  for (final item in phoneDests)
                    NavigationDestination(
                      icon: Icon(_icon(item)),
                      selectedIcon: Icon(_selectedIcon(item)),
                      label: _shortLabel(item),
                    ),
                ],
              ),
            ),
    );
  }

  void _open(Dest dest) => setState(() => _dest = dest);

  static String _shortLabel(Dest dest) => switch (dest) {
        Dest.dashboard => 'Home',
        Dest.inventory => 'Stock',
        Dest.devotees => 'People',
        Dest.issuance => 'Issue',
        Dest.settlement => 'Settle',
        Dest.reports => 'Reports',
        Dest.users => 'Users',
      };

  static String _label(Dest dest) => switch (dest) {
        Dest.dashboard => 'Dashboard',
        Dest.inventory => 'Inventory',
        Dest.devotees => 'People',
        Dest.issuance => 'Issue Books',
        Dest.settlement => 'Settle Payment',
        Dest.reports => 'Reports',
        Dest.users => 'User Access',
      };

  static IconData _icon(Dest dest) => switch (dest) {
        Dest.dashboard => Icons.dashboard_outlined,
        Dest.inventory => Icons.inventory_2_outlined,
        Dest.devotees => Icons.groups_outlined,
        Dest.issuance => Icons.outbox_outlined,
        Dest.settlement => Icons.payments_outlined,
        Dest.reports => Icons.insights_outlined,
        Dest.users => Icons.manage_accounts_outlined,
      };

  static IconData _selectedIcon(Dest dest) => switch (dest) {
        Dest.dashboard => Icons.dashboard_rounded,
        Dest.inventory => Icons.inventory_2_rounded,
        Dest.devotees => Icons.groups_rounded,
        Dest.issuance => Icons.outbox_rounded,
        Dest.settlement => Icons.payments_rounded,
        Dest.reports => Icons.insights_rounded,
        Dest.users => Icons.manage_accounts_rounded,
      };
}
