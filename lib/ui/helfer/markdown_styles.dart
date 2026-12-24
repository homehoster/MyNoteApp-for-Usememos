import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

/// Erstellt ein Markdown-Stylesheet mit Schriftfarben aus dem aktiven Theme.
MarkdownStyleSheet buildNoteMarkdownStyleSheet(
  BuildContext context, {
  TextStyle? paragraphStyle,
  TextStyle? tableHeadStyle,
  TextStyle? tableBodyStyle,
}) {
  final theme = Theme.of(context);
  final foreground = theme.colorScheme.onSurface;
  final baseStyle = MarkdownStyleSheet();
  final headingStyle = TextStyle(
    color: foreground,
    fontWeight: FontWeight.bold,
  );

  return baseStyle.copyWith(
    p: paragraphStyle ?? TextStyle(color: foreground),
    h1: headingStyle.copyWith(fontSize: 32),
    h2: headingStyle.copyWith(fontSize: 28),
    h3: headingStyle.copyWith(fontSize: 24),
    h4: headingStyle.copyWith(fontSize: 22),
    h5: headingStyle.copyWith(fontSize: 16),
    h6: headingStyle.copyWith(fontSize: 14),
    tableHead: tableHeadStyle ?? TextStyle(color: foreground),
    tableBody: tableBodyStyle ?? TextStyle(color: foreground),
  );
}
