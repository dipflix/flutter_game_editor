import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dart_vulkan/dart_vulkan.dart';
import 'editor_state.dart';

final editorProvider =
    StateNotifierProvider<EditorNotifier, EditorState>((_) => EditorNotifier());

class EditorNotifier extends StateNotifier<EditorState> {
  EditorNotifier() : super(EditorState());

  final _undo = UndoStack();

  // ---- Project ---------------------------------------------------------------

  void createProject(String name, String dirPath) {
    try {
      Directory(dirPath).createSync(recursive: true);
      final scene = Scene.defaultScene()..name = name;
      scene.save('$dirPath/scene.json');
      _undo.clear();
      state = EditorState(
        projectName: name,
        projectPath: dirPath,
        scene: scene,
        logs: ['Project "$name" created at $dirPath'],
      );
    } catch (e) {
      state = state.copyWith(logs: [...state.logs, 'Error creating project: $e']);
    }
  }

  void openProject(String dirPath) {
    final scene = Scene.tryLoad('$dirPath/scene.json');
    if (scene == null) {
      state = state.copyWith(
          logs: [...state.logs, 'Error: scene.json not found in $dirPath']);
      return;
    }
    _undo.clear();
    state = EditorState(
      projectName: scene.name,
      projectPath: dirPath,
      scene: scene,
      logs: ['Opened project "${scene.name}"'],
    );
  }

  void saveProject() {
    final path = state.projectPath;
    if (path == null) return;
    try {
      state.scene.save('$path/scene.json');
      state = state.copyWith(isDirty: false,
          logs: [...state.logs, 'Scene saved to $path/scene.json']);
    } catch (e) {
      state = state.copyWith(logs: [...state.logs, 'Save error: $e']);
    }
  }

  void closeProject() {
    _undo.clear();
    state = EditorState();
  }

  // ---- Selection -------------------------------------------------------------

  void selectNode(String? id) {
    if (state.selectedNodeId == id) return;
    state = state.copyWith(
      selectedNodeId: id,
      clearSelection: id == null,
    );
  }

  // ---- Scene mutations -------------------------------------------------------

  void addNode(MeshType type) {
    final id = 'node_${DateTime.now().millisecondsSinceEpoch}';
    const names = {
      MeshType.cube: 'Cube',
      MeshType.sphere: 'Sphere',
      MeshType.plane: 'Plane',
    };
    final node = SceneNode(
      id: id,
      name: '${names[type]}_${state.scene.nodes.length + 1}',
      meshType: type,
      position: const Vec3(0, 0.5, 0),
    );
    _undo.push(UndoKind.add, node.copyWith());
    state.scene.add(node);
    state = state.copyWith(
      selectedNodeId: id,
      isDirty: true,
      logs: [...state.logs, 'Added ${node.name}'],
    );
  }

  void deleteSelected() {
    final id = state.selectedNodeId;
    if (id == null) return;
    final node = state.scene.find(id);
    if (node == null) return;
    _undo.push(UndoKind.delete, node.copyWith());
    state.scene.remove(id);
    state = state.copyWith(
      clearSelection: true,
      isDirty: true,
      logs: [...state.logs, 'Deleted ${node.name}'],
    );
  }

  void renameNode(String id, String name) {
    final node = state.scene.find(id);
    if (node == null || node.name == name) return;
    _undo.push(UndoKind.transform, node.copyWith());
    node.name = name;
    state = state.copyWith(isDirty: true);
  }

  void setPosition(String id, Vec3 pos) {
    final node = state.scene.find(id);
    if (node == null) return;
    node.position = pos;
    state = state.copyWith(isDirty: true);
  }

  void setRotation(String id, Vec3 rot) {
    final node = state.scene.find(id);
    if (node == null) return;
    node.rotationDeg = rot;
    state = state.copyWith(isDirty: true);
  }

  void setScale(String id, Vec3 scale) {
    final node = state.scene.find(id);
    if (node == null) return;
    node.scale = scale;
    state = state.copyWith(isDirty: true);
  }

  void setColor(String id, double r, double g, double b) {
    final node = state.scene.find(id);
    if (node == null) return;
    node.color = Color(r, g, b, node.color.a);
    state = state.copyWith(isDirty: true);
  }

  void toggleVisibility(String id) {
    final node = state.scene.find(id);
    if (node == null) return;
    node.visible = !node.visible;
    state = state.copyWith(isDirty: true);
  }

  void undo() {
    final entry = _undo.pop();
    if (entry == null) {
      state = state.copyWith(logs: [...state.logs, 'Nothing to undo']);
      return;
    }
    final snap = entry.snapshot;
    switch (entry.kind) {
      case UndoKind.add:
        state.scene.remove(snap.id);
        state = state.copyWith(
          clearSelection: true,
          isDirty: true,
          logs: [...state.logs, 'Undo: removed ${snap.name}'],
        );
      case UndoKind.delete:
        state.scene.add(snap);
        state = state.copyWith(
          isDirty: true,
          logs: [...state.logs, 'Undo: restored ${snap.name}'],
        );
      case UndoKind.transform:
        final n = state.scene.find(snap.id);
        if (n != null) {
          n.name = snap.name;
          n.position = snap.position;
          n.rotationDeg = snap.rotationDeg;
          n.scale = snap.scale;
          n.color = snap.color;
          n.visible = snap.visible;
        }
        state = state.copyWith(
          isDirty: true,
          logs: [...state.logs, 'Undo: reverted ${snap.name}'],
        );
    }
  }

  // ---- Play mode -------------------------------------------------------------

  void play() => state = state.copyWith(
        isPlaying: true,
        isPaused: false,
        logs: [...state.logs, '▶ Play mode'],
      );

  void pause() => state = state.copyWith(
        isPaused: !state.isPaused,
        logs: [
          ...state.logs,
          state.isPaused ? '▶ Resumed' : '⏸ Paused',
        ],
      );

  void stop() => state = state.copyWith(
        isPlaying: false,
        isPaused: false,
        logs: [...state.logs, '⏹ Stopped'],
      );

  // ---- Console ---------------------------------------------------------------

  void clearLogs() => state = state.copyWith(logs: const []);

  void log(String msg) =>
      state = state.copyWith(logs: [...state.logs, msg]);
}
