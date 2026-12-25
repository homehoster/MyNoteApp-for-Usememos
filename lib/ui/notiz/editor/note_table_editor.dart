import 'package:material_ui/material_ui.dart';

import 'package:notiz_app/core/locales.dart';

import 'package:notiz_app/ui/gemeinsam/markdown/markdown_table.dart';

typedef _TableEditResult = ({List<List<String>> rows, List<String> separators});

/// Öffnet die geführte Verwaltung und gibt Markdown nur bei Bestätigung zurück.
Future<String?> showNoteTableEditor(
  BuildContext context,
  String markdown, {
  int? insertionOffset,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _TableManagerDialog(
      markdown: markdown,
      insertionOffset: insertionOffset,
    ),
  );
}

class _TableManagerDialog extends StatefulWidget {
  final String markdown;
  final int? insertionOffset;

  const _TableManagerDialog({
    required this.markdown,
    required this.insertionOffset,
  });

  @override
  State<_TableManagerDialog> createState() => _TableManagerDialogState();
}

class _TableManagerDialogState extends State<_TableManagerDialog> {
  late String _markdown = widget.markdown;
  late int? _insertionOffset = widget.insertionOffset;

  Future<void> _addTable() async {
    final result = await _editTable(
      [
        ['', ''],
        ['', ''],
      ],
      const ['---', '---'],
    );
    if (result == null || !mounted) return;
    final table = serializeMarkdownTable(result.rows, result.separators);
    setState(() {
      final offset = _insertionOffset;
      if (offset == null) {
        _markdown = _markdown.trim().isEmpty ? table : '$_markdown\n\n$table';
      } else {
        final inserted = insertMarkdownTableAt(_markdown, table, offset);
        _markdown = inserted.markdown;
        _insertionOffset = inserted.cursorOffset;
      }
    });
  }

  Future<_TableEditResult?> _editTable(
    List<List<String>> rows,
    List<String> separators,
  ) {
    return showDialog<_TableEditResult>(
      context: context,
      builder: (_) => _TableEditDialog(rows: rows, separators: separators),
    );
  }

  Future<void> _editBlock(MarkdownTableBlock block) async {
    final result = await _editTable(block.rows, block.separators);
    if (result == null || !mounted) return;
    final updated = serializeMarkdownTable(result.rows, result.separators);
    setState(() {
      final insertionOffset = _insertionOffset;
      if (insertionOffset != null && block.start < insertionOffset) {
        _insertionOffset =
            insertionOffset + updated.length - (block.end - block.start);
      }
      _markdown = _markdown.replaceRange(block.start, block.end, updated);
    });
  }

  Future<void> _deleteBlock(MarkdownTableBlock block) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('table_delete_title')),
        content: Text(tr('table_delete_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr('delete')),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return;
    setState(() {
      final insertionOffset = _insertionOffset;
      if (insertionOffset != null && block.start < insertionOffset) {
        _insertionOffset = insertionOffset <= block.end
            ? block.start
            : insertionOffset - (block.end - block.start);
      }
      _markdown = _markdown.replaceRange(block.start, block.end, '');
    });
  }

  @override
  Widget build(BuildContext context) {
    final tables = findMarkdownTables(_markdown);
    return AlertDialog(
      title: Text(tr('table_manage_title')),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < tables.length; index++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.table_chart_outlined),
                  title: Text(tr('table_number', {'number': '${index + 1}'})),
                  subtitle: Text(tables[index].rows.first.join(' | ')),
                  trailing: Wrap(
                    children: [
                      IconButton(
                        tooltip: tr('edit'),
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _editBlock(tables[index]),
                      ),
                      IconButton(
                        tooltip: tr('delete'),
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _deleteBlock(tables[index]),
                      ),
                    ],
                  ),
                ),
              if (tables.isEmpty) Text(tr('table_none')),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _addTable,
                  icon: const Icon(Icons.add),
                  label: Text(tr('table_add')),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr('cancel')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _markdown),
          child: Text(tr('save')),
        ),
      ],
    );
  }
}

class _TableEditDialog extends StatefulWidget {
  final List<List<String>> rows;
  final List<String> separators;

  const _TableEditDialog({required this.rows, required this.separators});

  @override
  State<_TableEditDialog> createState() => _TableEditDialogState();
}

class _TableEditDialogState extends State<_TableEditDialog> {
  late final List<List<TextEditingController>> _controllers = widget.rows
      .map(
        (row) => row.map((cell) => TextEditingController(text: cell)).toList(),
      )
      .toList();
  late final List<String> _separators = List.of(widget.separators);

  int get _columnCount => _controllers.first.length;

  void _addColumn() {
    setState(() {
      _separators.add('---');
      for (final row in _controllers) {
        row.add(TextEditingController());
      }
    });
  }

  void _removeColumn(int column) {
    if (_columnCount <= 1) return;
    setState(() {
      _separators.removeAt(column);
      for (final row in _controllers) {
        row.removeAt(column).dispose();
      }
    });
  }

  void _addRow() {
    setState(() {
      _controllers.add(
        List.generate(_columnCount, (_) => TextEditingController()),
      );
    });
  }

  void _removeRow(int row) {
    setState(() {
      for (final controller in _controllers.removeAt(row)) {
        controller.dispose();
      }
    });
  }

  void _save() {
    Navigator.pop(context, (
      rows: _controllers
          .map((row) => row.map((controller) => controller.text).toList())
          .toList(),
      separators: List.of(_separators),
    ));
  }

  @override
  void dispose() {
    for (final row in _controllers) {
      for (final controller in row) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(tr('table_edit_title')),
      content: SizedBox(
        width: 560,
        height: 340,
        child: Column(
          children: [
            Wrap(
              children: [
                TextButton.icon(
                  onPressed: _addColumn,
                  icon: const Icon(Icons.add),
                  label: Text(tr('table_column_add')),
                ),
                TextButton.icon(
                  onPressed: _addRow,
                  icon: const Icon(Icons.add),
                  label: Text(tr('table_row_add')),
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Table(
                    border: TableBorder.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    columnWidths: {
                      for (var column = 0; column < _columnCount; column++)
                        column: const FixedColumnWidth(170),
                      _columnCount: const FixedColumnWidth(48),
                    },
                    children: [
                      for (
                        var rowIndex = 0;
                        rowIndex < _controllers.length;
                        rowIndex++
                      )
                        TableRow(
                          decoration: rowIndex == 0
                              ? BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest
                                      .withValues(alpha: 0.45),
                                )
                              : null,
                          children: [
                            for (
                              var column = 0;
                              column < _columnCount;
                              column++
                            )
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                child: TextField(
                                  controller: _controllers[rowIndex][column],
                                  decoration: InputDecoration(
                                    labelText: rowIndex == 0
                                        ? tr('table_header')
                                        : tr('table_cell'),
                                    isDense: true,
                                    border: InputBorder.none,
                                    suffixIcon: rowIndex == 0
                                        ? IconButton(
                                            tooltip: tr('table_column_delete'),
                                            icon: const Icon(
                                              Icons.remove_circle_outline,
                                            ),
                                            onPressed: () =>
                                                _removeColumn(column),
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                            if (rowIndex == 0)
                              const SizedBox.shrink()
                            else
                              IconButton(
                                tooltip: tr('table_row_delete'),
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _removeRow(rowIndex),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr('cancel')),
        ),
        FilledButton(onPressed: _save, child: Text(tr('save'))),
      ],
    );
  }
}
