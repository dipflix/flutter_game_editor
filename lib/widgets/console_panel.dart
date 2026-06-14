import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../editor_colors.dart';
import '../state/editor_notifier.dart';

class ConsolePanel extends ConsumerStatefulWidget {
  const ConsolePanel({super.key});

  @override
  ConsumerState<ConsolePanel> createState() => _ConsolePanelState();
}

class _ConsolePanelState extends ConsumerState<ConsolePanel> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logs = ref.watch(editorProvider.select((s) => s.logs));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients &&
          _scroll.position.maxScrollExtent > 0) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });

    return SizedBox(
      height: 140,
      child: Column(
        children: [
          // Header
          Container(
            height: 28,
            color: EditorColors.bgHeader,
            padding: const EdgeInsets.only(left: 12, right: 8),
            child: Row(
              children: [
                const Text(
                  'CONSOLE',
                  style: TextStyle(
                      color: EditorColors.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8),
                ),
                const Spacer(),
                Text('${logs.length} lines',
                    style: const TextStyle(
                        color: EditorColors.textSecondary,
                        fontSize: 10)),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () =>
                      ref.read(editorProvider.notifier).clearLogs(),
                  child: const Text('Clear',
                      style: TextStyle(
                          color: EditorColors.accent, fontSize: 11)),
                ),
              ],
            ),
          ),
          // Log list
          Expanded(
            child: Container(
              color: const Color(0xFF141420),
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 4),
                itemCount: logs.length,
                itemBuilder: (_, i) => _LogLine(logs[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogLine extends StatelessWidget {
  final String message;
  const _LogLine(this.message);

  static Color _color(String m) {
    if (m.startsWith('Error')) return EditorColors.error;
    if (m.startsWith('▶')) return EditorColors.success;
    if (m.startsWith('⏸') || m.startsWith('⏹')) return EditorColors.warning;
    if (m.startsWith('Undo')) return const Color(0xFF82AAFF);
    return EditorColors.textSecondary;
  }

  @override
  Widget build(BuildContext context) {
    final c = _color(message);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Text(
        '> $message',
        style: TextStyle(
            color: c, fontSize: 11, fontFamily: 'monospace'),
      ),
    );
  }
}
