import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../editor_colors.dart';
import '../state/editor_notifier.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _nameCtrl = TextEditingController(text: 'my_game');
  final _pathCtrl = TextEditingController(text: r'C:\projects\my_game');
  bool _isCreating = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _pathCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EditorColors.bgDark,
      body: Center(
        child: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.view_in_ar, size: 72, color: EditorColors.accent),
              const SizedBox(height: 16),
              const Text(
                'Flutter Game Editor',
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: EditorColors.textPrimary),
              ),
              const SizedBox(height: 6),
              const Text('Powered by Vulkan',
                  style: TextStyle(fontSize: 13, color: EditorColors.textSecondary)),
              const SizedBox(height: 40),
              Row(children: [
                _tab('New Project', _isCreating,
                    () => setState(() => _isCreating = true)),
                const SizedBox(width: 8),
                _tab('Open Project', !_isCreating,
                    () => setState(() => _isCreating = false)),
              ]),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: EditorColors.bgPanel,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: EditorColors.border),
                ),
                child: _isCreating ? _buildCreate() : _buildOpen(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(String label, bool active, VoidCallback onTap) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: active ? EditorColors.accent : EditorColors.bgPanel,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: active ? EditorColors.accent : EditorColors.border),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : EditorColors.textSecondary,
                fontWeight:
                    active ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      );

  Widget _buildCreate() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _field('Project Name', _nameCtrl, 'e.g. my_game'),
          const SizedBox(height: 16),
          _field('Directory', _pathCtrl, r'e.g. C:\projects\my_game'),
          const SizedBox(height: 24),
          _primaryButton(
            Icons.create_new_folder,
            'Create Project',
            _onCreate,
          ),
        ],
      );

  Widget _buildOpen() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _field('Project Directory', _pathCtrl, r'e.g. C:\projects\my_game'),
          const SizedBox(height: 24),
          _primaryButton(Icons.folder_open, 'Open Project', _onOpen),
        ],
      );

  Widget _field(String label, TextEditingController ctrl, String hint) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: EditorColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            style: const TextStyle(color: EditorColors.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle:
                  const TextStyle(color: EditorColors.textSecondary),
              filled: true,
              fillColor: EditorColors.bgDark,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: EditorColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: EditorColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: EditorColors.accent),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
        ],
      );

  Widget _primaryButton(IconData icon, String label, VoidCallback onPressed) =>
      ElevatedButton.icon(
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: EditorColors.accent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: onPressed,
      );

  void _onCreate() {
    final name = _nameCtrl.text.trim();
    final path = _pathCtrl.text.trim();
    if (name.isEmpty || path.isEmpty) return;
    ref.read(editorProvider.notifier).createProject(name, path);
  }

  void _onOpen() {
    final path = _pathCtrl.text.trim();
    if (path.isEmpty) return;
    ref.read(editorProvider.notifier).openProject(path);
  }
}
