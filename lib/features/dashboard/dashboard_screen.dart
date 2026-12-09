import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/providers/store_provider.dart';
import '../../domain/live_metrics.dart';
import '../devotees/devotees_screen.dart';
import '../shell/home_shell.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key, required this.onOpen});

  final ValueChanged<Dest> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(storeProvider);
    final metrics = liveMetrics(data);
    final activity = recentActivity(data);
    final colors = context.jColors;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 720 ? 4 : 2;
            const spacing = 12.0;
            final cardWidth =
                (constraints.maxWidth - spacing * (cols - 1)) / cols;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                SizedBox(
                  width: cardWidth,
                  child: MetricCard(
                    label: 'Net books distributed',
                    value: '${metrics.netBooks}',
                    icon: Icons.menu_book_rounded,
                    iconBg: colors.infoBg,
                    iconFg: colors.infoFg,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: MetricCard(
                    label: 'Laxmi collected',
                    value: inr(metrics.laxmiCollected),
                    icon: Icons.currency_rupee_rounded,
                    iconBg: colors.successBg,
                    iconFg: colors.successFg,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: MetricCard(
                    label: 'Pending credit',
                    value: inr(metrics.pendingCredit),
                    icon: Icons.schedule_rounded,
                    iconBg: colors.warningBg,
                    iconFg: colors.warningFg,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: MetricCard(
                    label: 'Low stock items',
                    value: '${metrics.lowStock}',
                    icon: Icons.warning_amber_rounded,
                    iconBg: metrics.lowStock > 0
                        ? colors.dangerBg
                        : colors.warmCream,
                    iconFg: metrics.lowStock > 0
                        ? colors.dangerFg
                        : colors.mutedInk,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        const SectionHeader(title: 'Quick actions'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: () => onOpen(Dest.issuance),
              icon: const Icon(Icons.outbox_outlined),
              label: const Text('Issue Books'),
            ),
            FilledButton.tonalIcon(
              onPressed: () => onOpen(Dest.settlement),
              icon: const Icon(Icons.payments_outlined),
              label: const Text('Settle Payment'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => showDevoteeEditor(context, ref),
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: const Text('Add Person'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Recent activity'),
        const SizedBox(height: 10),
        if (activity.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'No issuances or settlements yet.',
                style: TextStyle(color: colors.mutedInk),
              ),
            ),
          )
        else
          for (final entry in activity) ...[
            _ActivityCard(entry: entry),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.entry});

  final ActivityEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.jColors;
    final isReceipt = entry.title.startsWith('ACK');

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: isReceipt ? colors.successBg : colors.infoBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(9),
                child: Icon(
                  isReceipt
                      ? Icons.receipt_long_rounded
                      : Icons.outbox_rounded,
                  size: 18,
                  color: isReceipt ? colors.successFg : colors.infoFg,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        entry.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(
                        label: isReceipt ? 'RECEIPT' : 'ISSUANCE',
                        tone: isReceipt ? BadgeTone.success : BadgeTone.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.detail,
                    style: TextStyle(fontSize: 13, color: colors.ink),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatDateTime(entry.at),
                    style: TextStyle(fontSize: 11, color: colors.mutedInk),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.iconBg,
    this.iconFg,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? iconBg;
  final Color? iconFg;

  @override
  Widget build(BuildContext context) {
    final colors = context.jColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: iconBg ?? colors.warmCream,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(7),
                  child: Icon(
                    icon,
                    size: 18,
                    color: iconFg ?? colors.ink,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.mutedInk,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 4),
            CurrencyText(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.ink,
                    letterSpacing: -0.4,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
