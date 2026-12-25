/// Ein erkannter Markdown-Tabellenblock innerhalb eines Quelldokuments.
class MarkdownTableBlock {
  final int start;
  final int end;
  final List<List<String>> rows;
  final List<String> separators;

  const MarkdownTableBlock({
    required this.start,
    required this.end,
    required this.rows,
    required this.separators,
  });

  String get markdown => serializeMarkdownTable(rows, separators);
}

/// Findet Tabellen mit Kopfzeile und Markdown-Trennzeile, ohne den Quelltext
/// selbst zu verändern.
List<MarkdownTableBlock> findMarkdownTables(String markdown) {
  final lines = markdown.split('\n');
  final offsets = <int>[];
  var offset = 0;
  for (final line in lines) {
    offsets.add(offset);
    offset += line.length + 1;
  }

  final tables = <MarkdownTableBlock>[];
  var lineIndex = 0;
  while (lineIndex + 1 < lines.length) {
    final header = _parseTableRow(lines[lineIndex]);
    final separators = _parseTableRow(lines[lineIndex + 1]);
    if (header == null ||
        separators == null ||
        separators.isEmpty ||
        !separators.every((cell) => RegExp(r'^:?-{3,}:?$').hasMatch(cell))) {
      lineIndex++;
      continue;
    }

    final rows = <List<String>>[header];
    var endLine = lineIndex + 1;
    var rowIndex = lineIndex + 2;
    while (rowIndex < lines.length) {
      final row = _parseTableRow(lines[rowIndex]);
      if (row == null) break;
      rows.add(row);
      endLine = rowIndex;
      rowIndex++;
    }

    final columnCount = separators.length;
    final normalizedRows = rows
        .map(
          (row) => List<String>.generate(
            columnCount,
            (column) => column < row.length ? row[column] : '',
          ),
        )
        .toList();
    tables.add(
      MarkdownTableBlock(
        start: offsets[lineIndex],
        end: offsets[endLine] + lines[endLine].length,
        rows: normalizedRows,
        separators: separators,
      ),
    );
    lineIndex = endLine + 1;
  }
  return tables;
}

/// Erstellt eine Markdown-Tabelle im selben Grundformat wie der Renderer.
String serializeMarkdownTable(
  List<List<String>> rows, [
  List<String>? separators,
]) {
  if (rows.isEmpty || rows.first.isEmpty) return '';
  final columns = rows.first.length;
  final normalized = rows
      .map(
        (row) => List<String>.generate(
          columns,
          (column) => column < row.length ? row[column] : '',
        ),
      )
      .toList();
  final separatorRow = List<String>.generate(
    columns,
    (column) =>
        column < (separators?.length ?? 0) ? separators![column] : '---',
  );
  String rowToMarkdown(List<String> row) =>
      '| ${row.map(_escapeCell).join(' | ')} |';

  return [
    rowToMarkdown(normalized.first),
    rowToMarkdown(separatorRow),
    for (final row in normalized.skip(1)) rowToMarkdown(row),
  ].join('\n');
}

/// Fügt eine Tabelle an einer Textposition als separaten Markdown-Block ein.
({String markdown, int cursorOffset}) insertMarkdownTableAt(
  String markdown,
  String table,
  int offset,
) {
  final position = offset.clamp(0, markdown.length).toInt();
  final before = markdown.substring(0, position);
  final after = markdown.substring(position);
  final prefix = before.isEmpty
      ? ''
      : before.endsWith('\n\n')
      ? ''
      : before.endsWith('\n')
      ? '\n'
      : '\n\n';
  final suffix = after.isEmpty
      ? ''
      : after.startsWith('\n\n')
      ? ''
      : after.startsWith('\n')
      ? '\n'
      : '\n\n';

  return (
    markdown: '$before$prefix$table$suffix$after',
    cursorOffset: before.length + prefix.length + table.length,
  );
}

List<String>? _parseTableRow(String line) {
  final trimmed = line.trim();
  if (!trimmed.contains('|')) return null;
  final withoutOuterPipes = trimmed
      .replaceFirst(RegExp(r'^\|'), '')
      .replaceFirst(RegExp(r'\|$'), '');
  final cells = <String>[];
  final cell = StringBuffer();
  var escaped = false;
  for (final character in withoutOuterPipes.split('')) {
    if (character == '|' && !escaped) {
      cells.add(cell.toString().trim().replaceAll(r'\|', '|'));
      cell.clear();
    } else {
      cell.write(character);
    }
    if (character == '\\') {
      escaped = !escaped;
    } else {
      escaped = false;
    }
  }
  cells.add(cell.toString().trim().replaceAll(r'\|', '|'));
  return cells;
}

String _escapeCell(String value) => value.replaceAll('|', r'\|');
