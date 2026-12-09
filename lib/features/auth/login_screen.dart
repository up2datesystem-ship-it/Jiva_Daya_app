import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/providers/store_provider.dart';
import '../../domain/jeevadaya_exception.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _pin = TextEditingController();
  UserRole _role = UserRole.admin;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  void _submit() {
    try {
      ref.read(authRepositoryProvider).login(role: _role, pin: _pin.text.trim());
    } on JeevadayaException catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ListView(
              padding: const EdgeInsets.all(24),
              shrinkWrap: true,
              children: [
                const Center(child: JeevadayaLogo(size: 84)),
                const SizedBox(height: 16),
                Text(
                  'Jeevadaya Marathon',
                  textAlign: TextAlign.center,
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.ink,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Book & Gift Distribution Ledger',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.mutedInk,
                  ),
                ),
                const SizedBox(height: 28),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SegmentedButton<UserRole>(
                          segments: const [
                            ButtonSegment(
                              value: UserRole.admin,
                              label: Text('Admin'),
                              icon: Icon(Icons.admin_panel_settings_outlined, size: 18),
                            ),
                            ButtonSegment(
                              value: UserRole.coordinator,
                              label: Text('Coordinator'),
                              icon: Icon(Icons.badge_outlined, size: 18),
                            ),
                          ],
                          selected: {_role},
                          onSelectionChanged: (value) =>
                              setState(() => _role = value.first),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _pin,
                          keyboardType: TextInputType.number,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'PIN',
                            prefixIcon: Icon(Icons.lock_outline),
                          ),
                          onSubmitted: (_) => _submit(),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Demo PINs: Admin 1111 · Coordinator 2222',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.mutedInk,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _submit,
                          child: const Text('Sign in'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
