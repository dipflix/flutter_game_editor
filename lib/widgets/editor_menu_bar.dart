import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dart_vulkan/dart_vulkan.dart' show MeshType;

import '../editor_colors.dart';
import '../state/editor_notifier.dart';

class EditorMenuBar extends ConsumerWidget {
  final String title;
  const EditorMenuBar({super.key, required this.title});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(editorProvider.notifier);

    return Container(
      height: 36,
      color: EditorColors.bgHeader,
      child: Row(
        children: [
          const SizedBox(width: 12),
          const Icon(Icons.view_in_ar, size: 16, color: EditorColors.accent),
          const SizedBox(width: 8),
          Text(title,
              style: const TextStyle(
                  color: EditorColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
          const Spacer(),
          _menu('File', [
            _item('Save', 'Ctrl+S', notifier.saveProject),
            _item('Close Project', null, notifier.closeProject),
          ]),
          _menu('Edit', [
            _item('Undo', 'Ctrl+Z', notifier.undo),
            _item('Delete Selected', 'Del', notifier.deleteSelected),
          ]),
          _menu('Add', [
            _item('Cube', null, () => notifier.addNode(MeshType.cube)),
            _item('Sphere', null, () => notifier.addNode(MeshType.sphere)),
            _item('Plane', null, () => notifier.addNode(MeshType.plane)),
          ]),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _menu(String label, List<PopupMenuEntry<VoidCallback>> items) =>
      PopupMenuButton<VoidCallback>(
        tooltip: '',
        offset: const Offset(0, 36),
        color: EditorColors.bgPanel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: EditorColors.border),
        ),
        onSelected: (fn) => fn(),
        itemBuilder: (_) => items,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Text(label,
              style: const TextStyle(
                  color: EditorColors.textPrimary, fontSize: 13)),
        ),
      );

  PopupMenuItem<VoidCallback> _item(
          String label, String? shortcut, VoidCallback fn) =>
      PopupMenuItem<VoidCallback>(
        value: fn,
        child: Row(
          children: [
            Expanded(
                child: Text(label,
                    style: const TextStyle(
                        color: EditorColors.textPrimary, fontSize: 13))),
            if (shortcut != null)
              Text(shortcut,
                  style: const TextStyle(
                      color: EditorColors.textSecondary, fontSize: 12)),
          ],
        ),
      );
}
