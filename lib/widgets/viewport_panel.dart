import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_vulkan/flutter_vulkan.dart';

import '../editor_colors.dart';
import '../state/editor_notifier.dart';
import '../viewport/editor_viewport_game.dart';

class ViewportPanel extends ConsumerStatefulWidget {
  const ViewportPanel({super.key});

  @override
  ConsumerState<ViewportPanel> createState() => _ViewportPanelState();
}

class _ViewportPanelState extends ConsumerState<ViewportPanel> {
  late final EditorViewportGame _game;
  Offset _dragStart = Offset.zero;
  bool _dragged = false;

  @override
  void initState() {
    super.initState();
    _game = EditorViewportGame();
  }

  @override
  void dispose() {
    _game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(editorProvider);
    // Push latest scene + selection into the game every build cycle.
    _game.updateScene(state.scene);
    _game.updateSelection(state.selectedNodeId);

    return Container(
      color: EditorColors.bgDark,
      child: Stack(
        children: [
          // ── Vulkan surface ──────────────────────────────────────────────
          Listener(
            onPointerDown: _onDown,
            onPointerMove: _onMove,
            onPointerUp: _onUp,
            onPointerSignal: _onSignal,
            child: VulkanGameView(key: ObjectKey(_game), game: _game),
          ),

          // ── Controls hint ───────────────────────────────────────────────
          const Positioned(
            bottom: 8,
            left: 8,
            child: _Hint(
                'LMB drag: orbit  ·  RMB/MMB drag: pan  ·  Scroll: zoom  ·  Click: select'),
          ),

          // ── Play-mode border ────────────────────────────────────────────
          if (state.isPlaying)
            IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: EditorColors.success, width: 2),
                ),
              ),
            ),

          // ── Play-mode badge ─────────────────────────────────────────────
          if (state.isPlaying)
            Positioned(
              top: 8,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: EditorColors.success.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    state.isPaused ? '⏸  PAUSED' : '▶  PLAYING',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _onDown(PointerDownEvent e) {
    _dragStart = e.localPosition;
    _dragged = false;
  }

  void _onMove(PointerMoveEvent e) {
    final dx = e.localDelta.dx;
    final dy = e.localDelta.dy;
    if (e.buttons & kPrimaryMouseButton != 0) {
      _game.onOrbitDrag(dx, dy);
    } else if (e.buttons & kSecondaryMouseButton != 0 ||
        e.buttons & kMiddleMouseButton != 0) {
      _game.onPan(dx, dy);
    }
    _dragged = true;
  }

  void _onUp(PointerUpEvent e) {
    final dist = (e.localPosition - _dragStart).distance;
    if (dist < 5 && !_dragged) {
      final hitId = _game.hitTest(e.localPosition.dx, e.localPosition.dy);
      ref.read(editorProvider.notifier).selectNode(hitId);
    }
  }

  void _onSignal(PointerSignalEvent e) {
    if (e is PointerScrollEvent) _game.onZoom(e.scrollDelta.dy);
  }
}

class _Hint extends StatelessWidget {
  final String text;
  const _Hint(this.text);

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white38, fontSize: 10)),
      );
}
