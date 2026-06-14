import 'package:dart_vulkan/dart_vulkan.dart';

class EditorState {
  final String? projectName;
  final String? projectPath;
  final Scene scene;
  final String? selectedNodeId;
  final bool isPlaying;
  final bool isPaused;
  final List<String> logs;
  final bool isDirty;

  EditorState({
    this.projectName,
    this.projectPath,
    Scene? scene,
    this.selectedNodeId,
    this.isPlaying = false,
    this.isPaused = false,
    List<String>? logs,
    this.isDirty = false,
  })  : scene = scene ?? Scene(),
        logs = logs ?? const [];

  bool get hasProject => projectPath != null;

  String get title => projectName == null
      ? 'Flutter Game Editor'
      : '$projectName${isDirty ? ' *' : ''}';

  EditorState copyWith({
    String? projectName,
    String? projectPath,
    Scene? scene,
    String? selectedNodeId,
    bool clearSelection = false,
    bool? isPlaying,
    bool? isPaused,
    List<String>? logs,
    bool? isDirty,
  }) =>
      EditorState(
        projectName: projectName ?? this.projectName,
        projectPath: projectPath ?? this.projectPath,
        scene: scene ?? this.scene,
        selectedNodeId:
            clearSelection ? null : (selectedNodeId ?? this.selectedNodeId),
        isPlaying: isPlaying ?? this.isPlaying,
        isPaused: isPaused ?? this.isPaused,
        logs: logs ?? this.logs,
        isDirty: isDirty ?? this.isDirty,
      );
}
