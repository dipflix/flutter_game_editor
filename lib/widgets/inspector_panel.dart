import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dart_vulkan/dart_vulkan.dart' show SceneNode, Vec3;

import '../editor_colors.dart';
import '../state/editor_notifier.dart';

class InspectorPanel extends ConsumerWidget {
  const InspectorPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(editorProvider);
    final node = state.selectedNodeId != null
        ? state.scene.find(state.selectedNodeId!)
        : null;

    return SizedBox(
      width: 280,
      child: Column(
        children: [
          _header('Inspector'),
          node == null
              ? const Expanded(
                  child: Center(
                    child: Text(
                      'Select an object\nto inspect properties',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: EditorColors.textSecondary, fontSize: 12),
                    ),
                  ),
                )
              : Expanded(child: _InspectorBody(node: node)),
        ],
      ),
    );
  }

  static Widget _header(String label) => Container(
        height: 32,
        color: EditorColors.bgHeader,
        padding: const EdgeInsets.only(left: 12, right: 4),
        alignment: Alignment.centerLeft,
        child: Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: EditorColors.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
      );
}

// ---------------------------------------------------------------------------

class _InspectorBody extends ConsumerStatefulWidget {
  final SceneNode node;
  const _InspectorBody({required this.node});

  @override
  ConsumerState<_InspectorBody> createState() => _InspectorBodyState();
}

class _InspectorBodyState extends ConsumerState<_InspectorBody> {
  late TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.node.name);
  }

  @override
  void didUpdateWidget(_InspectorBody old) {
    super.didUpdateWidget(old);
    if (old.node.id != widget.node.id) {
      _nameCtrl.text = widget.node.name;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(editorProvider.notifier);
    final n = widget.node;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        // ── Name ──────────────────────────────────────────────────────────
        _sectionLabel('Name'),
        TextField(
          controller: _nameCtrl,
          style: const TextStyle(
              color: EditorColors.textPrimary, fontSize: 13),
          onSubmitted: (v) => notifier.renameNode(n.id, v),
          decoration: _inputDeco(),
        ),
        const SizedBox(height: 16),

        // ── Transform ─────────────────────────────────────────────────────
        _sectionLabel('Transform'),
        _vec3Row('Position', n.position,
            (v) => notifier.setPosition(n.id, v)),
        const SizedBox(height: 8),
        _vec3Row('Rotation', n.rotationDeg,
            (v) => notifier.setRotation(n.id, v)),
        const SizedBox(height: 8),
        _vec3Row(
            'Scale', n.scale, (v) => notifier.setScale(n.id, v)),
        const SizedBox(height: 16),

        // ── Appearance ────────────────────────────────────────────────────
        _sectionLabel('Appearance'),
        Row(
          children: [
            const SizedBox(
                width: 72,
                child: Text('Color',
                    style: TextStyle(
                        color: EditorColors.textSecondary,
                        fontSize: 12))),
            Expanded(
              child: _FloatField(
                  label: 'R',
                  value: n.color.r,
                  onChanged: (v) =>
                      notifier.setColor(n.id, v, n.color.g, n.color.b)),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _FloatField(
                  label: 'G',
                  value: n.color.g,
                  onChanged: (v) =>
                      notifier.setColor(n.id, n.color.r, v, n.color.b)),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _FloatField(
                  label: 'B',
                  value: n.color.b,
                  onChanged: (v) =>
                      notifier.setColor(n.id, n.color.r, n.color.g, v)),
            ),
            const SizedBox(width: 8),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: Color.fromRGBO(
                  (n.color.r * 255).round(),
                  (n.color.g * 255).round(),
                  (n.color.b * 255).round(),
                  1,
                ),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: EditorColors.border),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // ── Delete ────────────────────────────────────────────────────────
        OutlinedButton.icon(
          icon: const Icon(Icons.delete_outline,
              size: 16, color: EditorColors.error),
          label: const Text('Delete Object',
              style: TextStyle(color: EditorColors.error)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: EditorColors.error),
          ),
          onPressed: notifier.deleteSelected,
        ),
      ],
    );
  }

  Widget _sectionLabel(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: EditorColors.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
      );

  Widget _vec3Row(String label, Vec3 value, void Function(Vec3) onChange) =>
      Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(label,
                style: const TextStyle(
                    color: EditorColors.textSecondary, fontSize: 12)),
          ),
          Expanded(
            child: _FloatField(
                label: 'X',
                value: value.x,
                onChanged: (v) => onChange(Vec3(v, value.y, value.z))),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _FloatField(
                label: 'Y',
                value: value.y,
                onChanged: (v) => onChange(Vec3(value.x, v, value.z))),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _FloatField(
                label: 'Z',
                value: value.z,
                onChanged: (v) => onChange(Vec3(value.x, value.y, v))),
          ),
        ],
      );

  static InputDecoration _inputDeco() => InputDecoration(
        filled: true,
        fillColor: EditorColors.bgDark,
        isDense: true,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: EditorColors.border)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: EditorColors.border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: EditorColors.accent)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      );
}

// ---------------------------------------------------------------------------

class _FloatField extends StatefulWidget {
  final String label;
  final double value;
  final void Function(double) onChanged;

  const _FloatField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  State<_FloatField> createState() => _FloatFieldState();
}

class _FloatFieldState extends State<_FloatField> {
  late TextEditingController _ctrl;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: _fmt(widget.value));
  }

  @override
  void didUpdateWidget(_FloatField old) {
    super.didUpdateWidget(old);
    if (!_editing && old.value != widget.value) {
      _ctrl.text = _fmt(widget.value);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  static String _fmt(double v) => v.toStringAsFixed(3);

  @override
  Widget build(BuildContext context) => TextField(
        controller: _ctrl,
        keyboardType: const TextInputType.numberWithOptions(
            signed: true, decimal: true),
        style: const TextStyle(
            color: EditorColors.textPrimary, fontSize: 11),
        onTap: () => _editing = true,
        onSubmitted: (v) {
          _editing = false;
          widget.onChanged(double.tryParse(v) ?? widget.value);
        },
        onEditingComplete: () => _editing = false,
        decoration: InputDecoration(
          labelText: widget.label,
          labelStyle: const TextStyle(
              color: EditorColors.textSecondary, fontSize: 9),
          filled: true,
          fillColor: EditorColors.bgDark,
          isDense: true,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(color: EditorColors.border)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(color: EditorColors.border)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(color: EditorColors.accent)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        ),
      );
}
