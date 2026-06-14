import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dart_vulkan/dart_vulkan.dart' show SceneNode, MeshType;

import '../editor_colors.dart';
import '../state/editor_notifier.dart';

class HierarchyPanel extends ConsumerWidget {
  const HierarchyPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(editorProvider);
    final notifier = ref.read(editorProvider.notifier);

    return SizedBox(
      width: 240,
      child: Column(
        children: [
          _PanelHeader(
            label: 'Hierarchy',
            trailing: Row(
              children: [
                _iconBtn(Icons.crop_square, 'Add Cube',
                    () => notifier.addNode(MeshType.cube)),
                _iconBtn(Icons.circle_outlined, 'Add Sphere',
                    () => notifier.addNode(MeshType.sphere)),
                _iconBtn(Icons.crop_landscape, 'Add Plane',
                    () => notifier.addNode(MeshType.plane)),
              ],
            ),
          ),
          Expanded(
            child: state.scene.nodes.isEmpty
                ? const Center(
                    child: Text(
                      'No objects.\nUse Add menu or toolbar.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: EditorColors.textSecondary, fontSize: 12),
                    ),
                  )
                : ListView.builder(
                    itemCount: state.scene.nodes.length,
                    itemBuilder: (_, i) {
                      final node = state.scene.nodes[i];
                      return _NodeTile(
                        node: node,
                        isSelected: node.id == state.selectedNodeId,
                        onSelect: () => notifier.selectNode(node.id),
                        onToggleVisibility: () =>
                            notifier.toggleVisibility(node.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, String tooltip, VoidCallback onTap) =>
      Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(icon, size: 14, color: EditorColors.textSecondary),
          ),
        ),
      );
}

class _NodeTile extends StatelessWidget {
  final SceneNode node;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onToggleVisibility;

  const _NodeTile({
    required this.node,
    required this.isSelected,
    required this.onSelect,
    required this.onToggleVisibility,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onSelect,
      child: Container(
        height: 28,
        color: isSelected ? EditorColors.selected : Colors.transparent,
        padding: const EdgeInsets.only(left: 12, right: 4),
        child: Row(
          children: [
            Icon(_meshIcon(node.meshType),
                size: 14, color: EditorColors.accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                node.name,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : EditorColors.textPrimary,
                  fontSize: 13,
                ),
              ),
            ),
            GestureDetector(
              onTap: onToggleVisibility,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  node.visible ? Icons.visibility : Icons.visibility_off,
                  size: 14,
                  color: node.visible
                      ? EditorColors.textSecondary
                      : EditorColors.border,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static IconData _meshIcon(MeshType t) => switch (t) {
        MeshType.cube => Icons.crop_square,
        MeshType.sphere => Icons.circle_outlined,
        MeshType.plane => Icons.crop_landscape,
      };
}

class _PanelHeader extends StatelessWidget {
  final String label;
  final Widget? trailing;
  const _PanelHeader({required this.label, this.trailing});

  @override
  Widget build(BuildContext context) => Container(
        height: 32,
        color: EditorColors.bgHeader,
        padding: const EdgeInsets.only(left: 12, right: 4),
        child: Row(
          children: [
            Text(
              label.toUpperCase(),
              style: const TextStyle(
                color: EditorColors.textSecondary,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
            const Spacer(),
            if (trailing != null) trailing!,
          ],
        ),
      );
}
