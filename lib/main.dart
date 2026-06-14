import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'editor_colors.dart';
import 'screens/welcome_screen.dart';
import 'screens/editor_screen.dart';
import 'state/editor_notifier.dart';

void main() {
  runApp(const ProviderScope(child: _EditorApp()));
}

class _EditorApp extends ConsumerWidget {
  const _EditorApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasProject =
        ref.watch(editorProvider.select((s) => s.hasProject));

    return MaterialApp(
      title: 'Flutter Game Editor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: EditorColors.accent,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: EditorColors.bgDark,
        dividerColor: EditorColors.border,
      ),
      home: hasProject ? const EditorScreen() : const WelcomeScreen(),
    );
  }
}
