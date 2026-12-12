import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/providers/store_provider.dart';
import '../../domain/jeevadaya_exception.dart';
import '../../domain/models/app_user.dart';

class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  late Future<List<AppUser>> _usersFuture =
      ref.read(storeProvider.notifier).fetchUsersAsync();

  void _reload() {
    setState(() {
      _usersFuture = ref.read(storeProvider.notifier).fetchUsersAsync();
    });
  }

  Future<void> _addUser() async {
    final created = await showDialog<AppUser>(
      context: context,
      builder: (_) => const _AddUserDialog(),
    );
    if (created != null && mounted) {
      _reload();
    }
  }

  Future<void> _toggleRole(AppUser user) async {
    final nextRole =
        user.role == UserRole.admin ? UserRole.coordinator : UserRole.admin;
    try {
      await ref.read(storeProvider.notifier).updateUserAsync(
            id: user.id,
            role: nextRole,
          );
      if (mounted) _reload();
    } on JeevadayaException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _toggleActive(AppUser user) async {
    try {
      await ref.read(storeProvider.notifier).updateUserAsync(
            id: user.id,
            isActive: !user.isActive,
          );
      if (mounted) _reload();
    } on JeevadayaException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _resetPin(AppUser user) async {
    final pinCtrl = TextEditingController();
    final newPin = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reset PIN · ${user.name}'),
        content: TextField(
          controller: pinCtrl,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'New PIN (min 4 chars)',
            prefixIcon: Icon(Icons.lock_reset_outlined),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, pinCtrl.text.trim()),
            child: const Text('Save PIN'),
          ),
        ],
      ),
    );
    pinCtrl.dispose();
    if (newPin == null || newPin.isEmpty || !mounted) return;
    try {
      await ref.read(storeProvider.notifier).updateUserAsync(
            id: user.id,
            pin: newPin,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PIN updated for ${user.email}')),
        );
      }
    } on JeevadayaException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jColors;
    final currentEmail =
        ref.watch(storeProvider.select((d) => d.session?.email ?? ''));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Grant login access by email and assign Admin or Coordinator role.',
                  style: TextStyle(fontSize: 13, color: colors.mutedInk),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: _addUser,
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Add user'),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<AppUser>>(
            future: _usersFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${snapshot.error}'),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: _reload,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }
              final users = snapshot.data ?? const [];
              if (users.isEmpty) {
                return const Center(child: Text('No users configured yet.'));
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                itemCount: users.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final user = users[index];
                  final isSelf =
                      currentEmail.isNotEmpty && user.email == currentEmail;
                  return _UserCard(
                    user: user,
                    isSelf: isSelf,
                    onToggleRole: () => _toggleRole(user),
                    onToggleActive: () => _toggleActive(user),
                    onResetPin: () => _resetPin(user),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.user,
    required this.isSelf,
    required this.onToggleRole,
    required this.onToggleActive,
    required this.onResetPin,
  });

  final AppUser user;
  final bool isSelf;
  final VoidCallback onToggleRole;
  final VoidCallback onToggleActive;
  final VoidCallback onResetPin;

  @override
  Widget build(BuildContext context) {
    final colors = context.jColors;
    final isAdmin = user.role == UserRole.admin;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isSelf ? '${user.name} (You)' : user.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.email,
                        style: TextStyle(fontSize: 13, color: colors.mutedInk),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: isAdmin ? 'Admin' : 'Coordinator',
                  tone: isAdmin ? BadgeTone.info : BadgeTone.neutral,
                ),
                const SizedBox(width: 6),
                StatusBadge(
                  label: user.isActive ? 'Active' : 'Disabled',
                  tone: user.isActive ? BadgeTone.success : BadgeTone.danger,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                OutlinedButton.icon(
                  onPressed: onToggleRole,
                  icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                  label: Text(
                    isAdmin ? 'Make Coordinator' : 'Make Admin',
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: onResetPin,
                  icon: const Icon(Icons.lock_reset_outlined, size: 16),
                  label: const Text('Reset PIN'),
                ),
                OutlinedButton.icon(
                  onPressed: onToggleActive,
                  icon: Icon(
                    user.isActive
                        ? Icons.block_outlined
                        : Icons.check_circle_outline,
                    size: 16,
                  ),
                  label: Text(user.isActive ? 'Disable' : 'Enable'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AddUserDialog extends ConsumerStatefulWidget {
  const _AddUserDialog();

  @override
  ConsumerState<_AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends ConsumerState<_AddUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pin = TextEditingController();
  UserRole _role = UserRole.coordinator;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pin.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      final created = await ref.read(storeProvider.notifier).createUserAsync(
            email: _email.text,
            name: _name.text,
            role: _role,
            pin: _pin.text,
          );
      if (mounted) Navigator.pop(context, created);
    } on JeevadayaException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jColors;
    return AlertDialog(
      title: const Text('Grant user access'),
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
                    hintText: 'e.g. HG Chaitanya Das',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Name is required.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Email address *',
                    hintText: 'devotee@iskconhubballi.com',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                  validator: (v) {
                    final email = (v ?? '').trim();
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                      return 'Enter a valid email address.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<UserRole>(
                  value: _role,
                  decoration: const InputDecoration(
                    labelText: 'Access level *',
                    prefixIcon: Icon(Icons.admin_panel_settings_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: UserRole.coordinator,
                      child: Text('Coordinator'),
                    ),
                    DropdownMenuItem(
                      value: UserRole.admin,
                      child: Text('Admin'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _role = value);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pin,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _save(),
                  decoration: const InputDecoration(
                    labelText: 'Initial PIN / Password *',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  validator: (v) => (v == null || v.trim().length < 4)
                      ? 'Minimum 4 characters required.'
                      : null,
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
          child: Text(_saving ? 'Saving...' : 'Grant access'),
        ),
      ],
    );
  }
}
