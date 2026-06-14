import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../editor_colors.dart';
import '../state/editor_notifier.dart';
import '../widgets/editor_menu_bar.dart';
import '../widgets/editor_toolbar.dart';
import '../widgets/hierarchy_panel.dart';
import '../widgets/inspector_panel.dart';
import '../widgets/viewport_panel.dart';
import '../widgets/console_panel.dart';

class EditorScreen extends ConsumerWidget {
  const EditorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = ref.watch(editorProvider.select((s) => s.title));
    final notifier = ref.read(editorProvider.notifier);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): () =>
            notifier.saveProject(),
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): () =>
            notifier.undo(),
        const SingleActivator(LogicalKeyboardKey.delete): () =>
            notifier.deleteSelected(),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: EditorColors.bgDark,
          body: Column(
            children: [
              EditorMenuBar(title: title),
              const EditorToolbar(),
              Expanded(
                child: Row(
                  children: [
                    const HierarchyPanel(),
                    const _Divider(),
                    const Expanded(child: ViewportPanel()),
                    const _Divider(),
                    const InspectorPanel(),
                  ],
                ),
              ),
              const _HDivider(),
              const ConsolePanel(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) =>
      const VerticalDivider(width: 1, thickness: 1, color: EditorColors.border);
}

class _HDivider extends StatelessWidget {
  const _HDivider();
  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, thickness: 1, color: EditorColors.border);
}
