import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dart_vulkan/dart_vulkan.dart' show MeshType;

import '../editor_colors.dart';
import '../state/editor_notifier.dart';

class EditorToolbar extends ConsumerWidget {
  const EditorToolbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(editorProvider);
    final notifier = ref.read(editorProvider.notifier);

    return Container(
      height: 44,
      color: EditorColors.bgPanel,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          // Add primitives
          _addBtn('Cube', Icons.crop_square,
              () => notifier.addNode(MeshType.cube)),
          _addBtn('Sphere', Icons.circle_outlined,
              () => notifier.addNode(MeshType.sphere)),
          _addBtn('Plane', Icons.crop_landscape,
              () => notifier.addNode(MeshType.plane)),
          const SizedBox(width: 8),
          const VerticalDivider(color: EditorColors.border, indent: 8, endIndent: 8),
          const SizedBox(width: 8),

          // Play controls (centred)
          const Spacer(),
          _playBtn(
            icon: Icons.play_arrow_rounded,
            label: 'Play',
            active: state.isPlaying && !state.isPaused,
            activeColor: EditorColors.success,
            enabled: !state.isPlaying,
            onTap: notifier.play,
          ),
          const SizedBox(width: 6),
          _playBtn(
            icon: Icons.pause_rounded,
            label: 'Pause',
            active: state.isPaused,
            activeColor: EditorColors.warning,
            enabled: state.isPlaying,
            onTap: notifier.pause,
          ),
          const SizedBox(width: 6),
          _playBtn(
            icon: Icons.stop_rounded,
            label: 'Stop',
            active: false,
            activeColor: EditorColors.error,
            enabled: state.isPlaying,
            onTap: notifier.stop,
          ),
          const Spacer(),

          // Dirty indicator
          if (state.isDirty)
            const Row(children: [
              Icon(Icons.circle, size: 7, color: EditorColors.warning),
              SizedBox(width: 4),
              Text('Unsaved',
                  style: TextStyle(
                      color: EditorColors.warning, fontSize: 11)),
              SizedBox(width: 12),
            ]),
        ],
      ),
    );
  }

  Widget _addBtn(String label, IconData icon, VoidCallback onTap) => Tooltip(
        message: 'Add $label',
        child: TextButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: 15, color: EditorColors.textSecondary),
          label: Text(label,
              style: const TextStyle(
                  color: EditorColors.textSecondary, fontSize: 12)),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      );

  Widget _playBtn({
    required IconData icon,
    required String label,
    required bool active,
    required Color activeColor,
    required bool enabled,
    required VoidCallback onTap,
  }) =>
      Tooltip(
        message: label,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? activeColor.withValues(alpha: 0.15) : Colors.transparent,
              border: Border.all(
                color: enabled ? activeColor : EditorColors.border,
                width: active ? 1.5 : 1,
              ),
            ),
            child: Icon(
              icon,
              size: 18,
              color: enabled ? activeColor : EditorColors.border,
            ),
          ),
        ),
      );
}
