import 'dart:ffi' as ffi;
import 'dart:math' as math;

import 'package:dart_vulkan/dart_vulkan.dart' as vk;
import 'package:flutter_vulkan/flutter_vulkan.dart';

/// Vulkan game instance that renders the editor scene.
///
/// The [ViewportPanel] widget holds one instance and pushes scene/selection
/// changes via [updateScene] / [updateSelection] before every frame.
class EditorViewportGame extends FlutterVulkanGame {
  // ---- Scene state (pushed from widget) ------------------------------------
  vk.Scene _scene = vk.Scene();
  String? _selectedId;

  // ---- Orbit camera --------------------------------------------------------
  double _azimuth = 225.0;
  double _elevation = 30.0;
  double _distance = 12.0;
  vk.Vec3 _target = const vk.Vec3(0, 0, 0);

  // ---- Mesh cache: node id → entry ----------------------------------------
  final Map<String, _MeshEntry> _meshCache = {};
  Map<vk.MeshType, vk.Mesh> _baseMeshes = {};
  vk.Mesh? _floorMesh;

  vk.Renderer3D? _renderer;
  int _surfW = 1, _surfH = 1;

  // ---- Called by ViewportPanel on every state change -----------------------

  void updateScene(vk.Scene s) => _scene = s;

  void updateSelection(String? id) {
    if (id == _selectedId) return;
    // Invalidate cached mesh for old and new selection so highlight updates.
    if (_selectedId != null) {
      _meshCache.remove(_selectedId);
      _meshCache.remove('__outline_$_selectedId');
    }
    if (id != null) {
      _meshCache.remove(id);
      _meshCache.remove('__outline_$id');
    }
    _selectedId = id;
  }

  // ---- Camera controls (driven by Listener in ViewportPanel) ---------------

  void onOrbitDrag(double dx, double dy) {
    _azimuth += dx * 0.4;
    _elevation = (_elevation - dy * 0.4).clamp(-85.0, 85.0);
  }

  void onPan(double dx, double dy) {
    final cam = _buildCamera();
    final forward = (cam.target - cam.position).normalized();
    final right = forward.cross(cam.up).normalized();
    final up = right.cross(forward).normalized();
    final speed = _distance * 0.0012;
    _target = _target - right * (dx * speed) + up * (dy * speed);
  }

  void onZoom(double delta) {
    _distance = (_distance * (1.0 - delta * 0.0012)).clamp(0.5, 200.0);
  }

  void focusSelected() {
    final node = _scene.find(_selectedId ?? '');
    if (node != null) {
      _target = node.position;
      _distance = 8.0;
    }
  }

  // ---- Raycast click-to-select (called from ViewportPanel) -----------------

  String? hitTest(double mouseX, double mouseY) {
    final cam = _buildCamera();
    final forward = (cam.target - cam.position).normalized();
    final right = forward.cross(cam.up).normalized();
    final up = right.cross(forward).normalized();

    final caster = vk.RayCaster(
      eye: cam.position,
      forward: forward,
      right: right,
      up: up,
      fovDegrees: cam.fovDegrees,
    );

    final rayDir = caster.rayDirection(mouseX, mouseY, _surfW, _surfH);

    String? nearestId;
    double nearestDist = double.infinity;

    for (final node in _scene.nodes) {
      if (!node.visible) continue;
      final wm = _scene.worldMatrix(node.id);
      final bounds = node.worldBounds(wm);
      final dist = caster.intersectAABB(rayDir, bounds.min, bounds.max);
      if (dist != null && dist < nearestDist) {
        nearestDist = dist;
        nearestId = node.id;
      }
    }
    return nearestId;
  }

  // ---- FlutterVulkanGame ---------------------------------------------------

  @override
  Future<void> onLoad(FlutterVulkanContext ctx) async {
    _renderer = ctx.createRenderer();
    _baseMeshes = {
      vk.MeshType.cube: vk.Mesh.box(w: 1, h: 1, d: 1),
      vk.MeshType.sphere: vk.Mesh.sphere(radius: 0.5, rings: 16, segments: 24),
      vk.MeshType.plane: vk.Mesh.plane(w: 1, d: 1),
    };
    _floorMesh = vk.Mesh.checkerboard(
      tilesX: 24,
      tilesZ: 24,
      tileSize: 1,
      colorA: const vk.Color(0.12, 0.12, 0.15),
      colorB: const vk.Color(0.15, 0.15, 0.19),
    );
  }

  @override
  void onRenderFrame(ffi.DynamicLibrary lib, int width, int height) {
    _surfW = width;
    _surfH = height;
    final r = _renderer;
    if (r == null || !r.beginFrame()) return;

    final cam = _buildCamera();
    final vp = cam.viewProjection(width / height);

    // Floor
    if (_floorMesh != null) {
      r.drawMesh(_floorMesh!, mvp: vp * vk.Transform3D().modelMatrix());
    }

    // Scene nodes
    for (final node in _scene.nodes) {
      if (!node.visible) continue;
      final worldMat = _scene.worldMatrix(node.id);
      final t = vk.Transform3D(
        position: node.position,
        rotationDeg: node.rotationDeg,
        scale: node.scale,
      );
      r.drawMesh(_getNodeMesh(node), mvp: vp * worldMat, normalMat: t.normalMatrix());

      // Selection: inverted-hull outline drawn slightly larger
      if (node.id == _selectedId) {
        final ts = vk.Transform3D(
          position: node.position,
          rotationDeg: node.rotationDeg,
          scale: node.scale * 1.07,
        );
        r.drawMesh(_getOutlineMesh(node),
            mvp: vp * ts.modelMatrix(), normalMat: ts.normalMatrix());
      }
    }

    r.endFrame();
  }

  @override
  void dispose() {
    _meshCache.clear();
    super.dispose();
  }

  // ---- Helpers -------------------------------------------------------------

  vk.Camera _buildCamera() {
    final az = _azimuth * math.pi / 180;
    final el = _elevation * math.pi / 180;
    return vk.Camera(
      position: vk.Vec3(
        _target.x + _distance * math.cos(el) * math.sin(az),
        _target.y + _distance * math.sin(el),
        _target.z + _distance * math.cos(el) * math.cos(az),
      ),
      target: _target,
      up: const vk.Vec3(0, 1, 0),
      fovDegrees: 60,
      near: 0.05,
      far: 500,
    );
  }

  static String _colorKey(vk.Color c) =>
      '${c.r.toStringAsFixed(3)},${c.g.toStringAsFixed(3)},'
      '${c.b.toStringAsFixed(3)},${c.a.toStringAsFixed(3)}';

  vk.Mesh _getNodeMesh(vk.SceneNode node) {
    final ck = _colorKey(node.color);
    final cached = _meshCache[node.id];
    if (cached != null &&
        cached.type == node.meshType &&
        cached.colorKey == ck) {
      return cached.mesh;
    }
    final base = _baseMeshes[node.meshType] ?? _baseMeshes[vk.MeshType.cube]!;
    final mesh = base.withColor(node.color);
    _meshCache[node.id] = _MeshEntry(node.meshType, ck, mesh);
    return mesh;
  }

  vk.Mesh _getOutlineMesh(vk.SceneNode node) {
    final outlineKey = '__outline_${node.id}';
    final ck = _colorKey(node.color);
    final cached = _meshCache[outlineKey];
    if (cached != null && cached.type == node.meshType && cached.colorKey == ck) {
      return cached.mesh;
    }
    const outlineColor = vk.Color(1.0, 0.75, 0.2, 1.0);
    final base = _baseMeshes[node.meshType] ?? _baseMeshes[vk.MeshType.cube]!;
    final outline = base.withColor(outlineColor).invertedWinding();
    _meshCache[outlineKey] = _MeshEntry(node.meshType, ck, outline);
    return outline;
  }
}

class _MeshEntry {
  final vk.MeshType type;
  final String colorKey;
  final vk.Mesh mesh;
  const _MeshEntry(this.type, this.colorKey, this.mesh);
}
