import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'data/providers/store_provider.dart';
import 'features/auth/login_screen.dart';
import 'features/shell/home_shell.dart';

class JeevadayaApp extends ConsumerWidget {
  const JeevadayaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(storeProvider.select((data) => data.session));
    return MaterialApp(
      title: 'Jeevadaya Marathon',
      theme: buildAppTheme(),
      home: session == null ? const LoginScreen() : const HomeShell(),
    );
  }
}
