import 'package:material_ui/material_ui.dart';

import 'package:notiz_app/core/locales.dart';

/// Umschalter Ansicht (0) / Editor (1) / Markdown (2).
class NoteModeSwitch extends StatelessWidget {
  final int mode;
  final ValueChanged<int> onChanged;
  const NoteModeSwitch({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: SegmentedButton<int>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(
            value: 0, // Ansicht
            icon: const Icon(Icons.visibility_outlined),
            label: Text(tr('view')),
          ),
          ButtonSegment(
            value: 1, // Editor
            icon: const Icon(Icons.edit_note),
            label: Text(tr('mode_editor')),
          ),
          const ButtonSegment(
            value: 2, // Markdown
            icon: Icon(Icons.code),
            label: Text('Markdown'),
          ),
        ],
        selected: {mode},
        onSelectionChanged: (v) => onChanged(v.first),
      ),
    );
  }
}
