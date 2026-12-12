import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/providers/store_provider.dart';
import '../../domain/jeevadaya_exception.dart';
import '../../domain/models/devotee.dart';
import '../receipts/pdf_actions_screen.dart';

class DevoteesScreen extends ConsumerStatefulWidget {
  const DevoteesScreen({super.key});

  @override
  ConsumerState<DevoteesScreen> createState() => _DevoteesScreenState();
}

class _DevoteesScreenState extends ConsumerState<DevoteesScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(storeProvider);
    final query = _search.text.trim().toLowerCase();
    final devotees = data.devotees.where((devotee) {
      if (query.isEmpty) return true;
      return devotee.fullName.toLowerCase().contains(query) ||
          devotee.phoneNumber.contains(query);
    }).toList();
    final isAdmin = data.session?.role == UserRole.admin;
    final colors = context.jColors;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _search,
                  decoration: const InputDecoration(
                    labelText: 'Search name or phone',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                onPressed: () => _editDevotee(context),
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Add person'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            itemCount: devotees.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final devotee = devotees[index];
              final initial = devotee.fullName.isNotEmpty
                  ? devotee.fullName[0].toUpperCase()
                  : '?';
              final netBooks =
                  devotee.totalBooksTaken - devotee.totalBooksReturned;

              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _open(context, devotee, isAdmin),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: devotee.isBlacklisted
                              ? colors.dangerBg
                              : colors.infoBg,
                          child: Text(
                            initial,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: devotee.isBlacklisted
                                  ? colors.dangerFg
                                  : colors.infoFg,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                devotee.fullName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                [
                                  devotee.phoneNumber,
                                  if (devotee.groupOrCounselor != null)
                                    devotee.groupOrCounselor!,
                                  'Books $netBooks',
                                ].join(' · '),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.mutedInk,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            StatusBadge(
                              label: inr(devotee.currentPendingDue),
                              tone: devotee.currentPendingDue > 0
                                  ? BadgeTone.warning
                                  : BadgeTone.success,
                            ),
                            if (devotee.isBlacklisted) ...[
                              const SizedBox(height: 4),
                              const StatusBadge(
                                label: 'BLACKLISTED',
                                tone: BadgeTone.danger,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _editDevotee(BuildContext context, [Devotee? devotee]) {
    return showDevoteeEditor(context, ref, devotee);
  }

  Future<void> _open(BuildContext context, Devotee devotee, bool isAdmin) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _DevoteeSheet(devoteeId: devotee.id, isAdmin: isAdmin),
    );
  }
}

class _DevoteeSheet extends ConsumerStatefulWidget {
  const _DevoteeSheet({required this.devoteeId, required this.isAdmin});

  final String devoteeId;
  final bool isAdmin;

  @override
  ConsumerState<_DevoteeSheet> createState() => _DevoteeSheetState();
}

class _DevoteeSheetState extends ConsumerState<_DevoteeSheet> {
  late final TextEditingController _reason;
  bool? _pendingBlacklist;
  String? _blacklistError;

  @override
  void initState() {
    super.initState();
    final devotee = ref
        .read(storeProvider)
        .devotees
        .firstWhere((d) => d.id == widget.devoteeId);
    _reason = TextEditingController(text: devotee.blacklistReason ?? '');
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(storeProvider);
    final devotee =
        data.devotees.firstWhere((d) => d.id == widget.devoteeId);
    final issuances =
        data.issuances.where((row) => row.devoteeId == devotee.id).toList()
          ..sort((a, b) => b.issuedAt.compareTo(a.issuedAt));
    final payments =
        data.payments.where((row) => row.devoteeId == devotee.id).toList()
          ..sort((a, b) => b.paidAt.compareTo(a.paidAt));
    final colors = context.jColors;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.82,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        devotee.fullName,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${devotee.phoneNumber} · Due ${inr(devotee.currentPendingDue)}',
                        style: TextStyle(color: colors.mutedInk),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: devotee.currentPendingDue > 0
                      ? 'DUE ${inr(devotee.currentPendingDue)}'
                      : 'SETTLED',
                  tone: devotee.currentPendingDue > 0
                      ? BadgeTone.warning
                      : BadgeTone.success,
                ),
              ],
            ),
            if (devotee.isBlacklisted) ...[
              const SizedBox(height: 12),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.dangerBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(Icons.block, color: colors.dangerFg),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          devotee.blacklistReason ?? 'Blacklisted',
                          style: TextStyle(
                            color: colors.dangerFg,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (widget.isAdmin) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Blacklist devotee',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        value: _pendingBlacklist ?? devotee.isBlacklisted,
                        onChanged: (value) {
                          setState(() {
                            _blacklistError = null;
                            if (!value) {
                              _pendingBlacklist = null;
                              _save(devotee, false);
                            } else if (_reason.text.trim().isNotEmpty) {
                              _pendingBlacklist = null;
                              _save(devotee, true);
                            } else {
                              _pendingBlacklist = true;
                            }
                          });
                        },
                      ),
                      if (_pendingBlacklist == true || devotee.isBlacklisted) ...[
                        TextField(
                          controller: _reason,
                          decoration: const InputDecoration(
                            labelText: 'Blacklist reason',
                            hintText: 'Enter reason before saving',
                          ),
                          onSubmitted: (_) => _save(devotee, true),
                        ),
                        if (_blacklistError != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            _blacklistError!,
                            style: TextStyle(
                              color: colors.dangerFg,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.tonal(
                            onPressed: () => _save(devotee, true),
                            child: Text(
                              devotee.isBlacklisted
                                  ? 'Update reason'
                                  : 'Confirm blacklist',
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => _edit(devotee),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit'),
              ),
            ),
            const SizedBox(height: 20),
            const SectionHeader(title: 'Issuances'),
            const SizedBox(height: 8),
            if (issuances.isEmpty)
              Text('No issuances yet.', style: TextStyle(color: colors.mutedInk))
            else
              for (final issuance in issuances) ...[
                Card(
                  child: ListTile(
                    title: Text(
                      '${issuance.id} · ${issuanceStatusLabel(issuance.status)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${formatDateTime(issuance.issuedAt)} · By ${issuance.issuedByCoordinatorName} · Due ${inr(issuance.remainingBalance)}',
                    ),
                    trailing: IconButton(
                      tooltip: 'Open slip',
                      onPressed: () => openIssuanceSlip(context, issuance.id),
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
            const SizedBox(height: 16),
            const SectionHeader(title: 'Receipts'),
            const SizedBox(height: 8),
            if (payments.isEmpty)
              Text('No payments yet.', style: TextStyle(color: colors.mutedInk))
            else
              for (final payment in payments) ...[
                Card(
                  child: ListTile(
                    title: Text(
                      payment.receiptNumber,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${formatDateTime(payment.paidAt)} · ${inr(payment.amountPaid)}',
                    ),
                    trailing: IconButton(
                      tooltip: 'Open receipt',
                      onPressed: () =>
                          openAcknowledgment(context, payment.receiptNumber),
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
          ],
        ),
      ),
    );
  }

  Future<void> _edit(Devotee devotee) {
    return showDevoteeEditor(context, ref, devotee);
  }

  Future<void> _save(Devotee devotee, bool blacklisted) async {
    try {
      await ref.read(storeProvider.notifier).setBlacklistAsync(
            devoteeId: devotee.id,
            blacklisted: blacklisted,
            reason: _reason.text,
          );
      if (!mounted) return;
      setState(() {
        _pendingBlacklist = null;
        _blacklistError = null;
      });
    } on JeevadayaException catch (error) {
      if (mounted) setState(() => _blacklistError = error.message);
    }
  }
}

Future<Devotee?> showDevoteeEditor(
  BuildContext context,
  WidgetRef ref, [
  Devotee? devotee,
]) {
  return showDialog<Devotee>(
    context: context,
    builder: (context) => _DevoteeEditor(devotee: devotee),
  );
}

class _DevoteeEditor extends ConsumerStatefulWidget {
  const _DevoteeEditor({required this.devotee});

  final Devotee? devotee;

  @override
  ConsumerState<_DevoteeEditor> createState() => _DevoteeEditorState();
}

class _DevoteeEditorState extends ConsumerState<_DevoteeEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.devotee?.fullName ?? '');
  late final TextEditingController _phone =
      TextEditingController(text: widget.devotee?.phoneNumber ?? '');
  late final TextEditingController _group =
      TextEditingController(text: widget.devotee?.groupOrCounselor ?? '');
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _group.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.devotee != null;
    final colors = context.jColors;
    return AlertDialog(
      title: Text(editing ? 'Edit person' : 'Add person'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Full name *',
                    hintText: 'e.g. Bhakta Ramesh',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Full name is required.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: const InputDecoration(
                    labelText: '10-digit phone *',
                    hintText: '9845851828',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (value) {
                    final digits = (value ?? '').trim();
                    if (!RegExp(r'^\d{10}$').hasMatch(digits)) {
                      return 'Enter a valid 10-digit mobile number.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _group,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _save(),
                  decoration: const InputDecoration(
                    labelText: 'Group or counselor (optional)',
                    hintText: 'e.g. Youth Forum / HG Chaitanya Das',
                    prefixIcon: Icon(Icons.groups_outlined),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.dangerBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: colors.dangerFg,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _error = null;
      _saving = true;
    });
    final store = ref.read(storeProvider.notifier);
    try {
      final existing = widget.devotee;
      if (existing == null) {
        final created = await store.addDevoteeAsync(
          fullName: _name.text,
          phoneNumber: _phone.text,
          groupOrCounselor: _group.text,
        );
        if (mounted) Navigator.pop(context, created);
      } else {
        await store.updateDevoteeAsync(
          id: existing.id,
          fullName: _name.text,
          phoneNumber: _phone.text,
          groupOrCounselor: _group.text,
        );
        if (!mounted) return;
        final updated =
            ref.read(storeProvider).devotees.firstWhere((d) => d.id == existing.id);
        Navigator.pop(context, updated);
      }
    } on JeevadayaException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

