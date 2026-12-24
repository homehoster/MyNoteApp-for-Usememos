import 'package:material_ui/material_ui.dart';

import 'package:notiz_app/core/locales.dart';
import 'package:notiz_app/ui/hauptanzeige/home_screen.dart';
// import 'package:notiz_app/ui/notiz/navigation/note_toc.dart';
import 'package:notiz_app/ui/einstellungen/settings_screen.dart';
import 'package:notiz_app/ui/gemeinsam/widgets/app_version_text.dart';

/// Seitenmenü mit dem Inhaltsverzeichnis (Überschriften) der Notiz.
class NoteContentsDrawer extends StatelessWidget {
  final NoteNavigation navigation;
  final VoidCallback onClose;

  /// Wird mit der Textposition der gewählten Überschrift aufgerufen.
  final ValueChanged<int> onSelect;

  const NoteContentsDrawer({
    super.key,
    required this.navigation,
    required this.onClose,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: IconButton(
                tooltip: tr('close_contents'),
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  );
                },
              ),
              title: Text(
                tr('table_of_contents'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: navigation.entries.length,
                itemBuilder: (context, index) {
                  final entry = navigation.entries[index];
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsetsDirectional.only(
                      start: 16.0 + (entry.level - 1) * 16,
                      end: 16,
                    ),
                    title: Text(
                      entry.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => onSelect(entry.offset),
                  );
                },
              ),
            ),
            // Unten verankert: Einstellungen und App-Version.
            const Divider(height: 1),
            ListTile(
              dense: true,
              leading: const Icon(Icons.settings_outlined),
              title: Text(tr('settings')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Center(
                child: AppVersionText(
                  showBuild: false,
                  prefix: '${tr('my_notes')} v',
                  style: TextStyle(color: Colors.grey[400], fontSize: 11),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stellt das Inhaltsverzeichnis einer Notiz und die Auflösung ihrer Anker bereit.
///
/// Die Datei liest Überschriften und benannte HTML-Anker aus dem Markdown,
/// ohne deren Quelltext zu verändern. Damit können Überschriftenmenü und
/// interne Markdown-Links beim späteren Scrollen auf Textpositionen springen.

class NoteTocEntry {
  /// Sichtbarer Text der Überschrift bzw. des HTML-Ankers.
  final String title;

  /// Überschriftenebene: 1 für `#`, 2 für `##` usw.
  final int level;

  /// Zeichenposition in der Notiz, auf die gesprungen werden soll.
  final int offset;

  const NoteTocEntry({
    required this.title,
    required this.level,
    required this.offset,
  });
}

class NoteNavigation {
  /// Reihenfolge der Einträge, die im Inhaltsverzeichnis angezeigt werden.
  final List<NoteTocEntry> entries;

  /// Verknüpft Überschrift-Slugs und HTML-Anker mit ihren Textpositionen.
  final Map<String, int> anchorOffsets;

  const NoteNavigation({required this.entries, required this.anchorOffsets});
}

/// Erkennt Markdown-Überschriften mit maximal drei führenden Leerzeichen.
final _headingPattern = RegExp(r'^ {0,3}(#{1,6})\s+(.+?)\s*#*\s*$');

/// Erkennt öffnende HTML-Ankertags innerhalb einer Textzeile.
final _anchorTagPattern = RegExp(r'<a\b[^>]*>', caseSensitive: false);

/// Extrahiert ein `id`- oder `name`-Attribut aus einem HTML-Ankertag.
final _anchorAttributePattern = RegExp(
  r'''(?:^|\s)(?:id|name)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>]+))''',
  caseSensitive: false,
);

/// Erkennt den Beginn oder das Ende eines Markdown-Codeblocks.
final _fencePattern = RegExp(r'^ {0,3}(`{3,}|~{3,})');

/// Erstellt aus Markdown eine Inhaltsverzeichnis- und Ankerstruktur.
///
/// Überschriften werden mit ihrer Ebene und Zeichenposition erfasst.
/// HTML-Anker werden mit dem folgenden Inhalt verknüpft und können auch
/// selbstständig als Eintrag erscheinen. Überschriften und Anker in
/// Codeblöcken mit Backticks oder Tilden werden ignoriert.
NoteNavigation buildNoteNavigation(String content) {
  final entries = <NoteTocEntry>[];
  final anchorOffsets = <String, int>{};

  // Merkt sich benannte Anker, denen noch keine Überschrift zugeordnet wurde.
  final unassignedAnchors = <String, int>{};

  // Sammelt Anker direkt vor der nächsten Überschrift als gemeinsame Position.
  final pendingAnchors = <int>[];

  // Verhindert doppelte Slugs, indem erneut vorkommende Namen durchnummeriert werden.
  final slugCounts = <String, int>{};
  var previousHeadingOffset = 0;
  String? fenceCharacter;
  var fenceLength = 0;
  var lineStart = 0;
  final newlines = RegExp(r'\r\n|\r|\n').allMatches(content).toList();
  var newlineIndex = 0;

  // Jede Zeile wird einzeln ausgewertet, damit Codeblöcke und Zeichenpositionen
  // zuverlässig berücksichtigt werden können.
  while (lineStart < content.length) {
    final newline = newlineIndex < newlines.length
        ? newlines[newlineIndex++]
        : null;
    final lineEnd = newline?.start ?? content.length;
    final line = content.substring(lineStart, lineEnd);

    final fence = _fencePattern.firstMatch(line);
    if (fenceCharacter != null) {
      // Innerhalb eines Codeblocks werden weder Überschriften noch Anker erfasst.
      if (fence != null &&
          fence.group(1)![0] == fenceCharacter &&
          fence.group(1)!.length >= fenceLength) {
        fenceCharacter = null;
      }
    } else if (fence != null) {
      // Das umgebende Zeichen und die Mindestlänge bestimmen das Blockende.
      fenceCharacter = fence.group(1)![0];
      fenceLength = fence.group(1)!.length;
    } else {
      // HTML-Anker werden gespeichert und bis zur nächsten Überschrift vorgemerkt.
      for (final tag in _anchorTagPattern.allMatches(line)) {
        final attribute = _anchorAttributePattern.firstMatch(tag.group(0)!);
        final id =
            attribute?.group(1) ?? attribute?.group(2) ?? attribute?.group(3);
        if (id != null && id.isNotEmpty) {
          anchorOffsets.putIfAbsent(id, () => lineStart + tag.start);
          unassignedAnchors.putIfAbsent(id, () => lineStart + tag.start);
          pendingAnchors.add(lineStart + tag.start);
        }
      }

      final heading = _headingPattern.firstMatch(line);
      if (heading != null) {
        final title = _plainHeading(heading.group(2)!);
        if (title.isNotEmpty) {
          // Slug-Namen werden für Markdown-kompatible und eindeutige Links erzeugt.
          final slug = _uniqueSlug(title, slugCounts);
          anchorOffsets.putIfAbsent(slug, () => lineStart);
          entries.add(
            NoteTocEntry(
              title: title,
              level: heading.group(1)!.length,
              offset: pendingAnchors.isEmpty ? lineStart : pendingAnchors.first,
            ),
          );
        }
        unassignedAnchors.removeWhere(
          (_, offset) => pendingAnchors.contains(offset),
        );
        pendingAnchors.clear();
        previousHeadingOffset = lineStart;
      } else if (lineStart > previousHeadingOffset &&
          removeHtmlAnchorTags(line).trim().isNotEmpty) {
        // Sichtbarer Inhalt trennt einen vorgemerkten Anker von späteren Überschriften.
        pendingAnchors.clear();
      }
    }

    if (newline == null) break;
    lineStart = newline.end;
  }

  entries.addAll(
    unassignedAnchors.entries.map(
      (entry) => NoteTocEntry(title: entry.key, level: 1, offset: entry.value),
    ),
  );
  entries.sort((a, b) => a.offset.compareTo(b.offset));
  return NoteNavigation(entries: entries, anchorOffsets: anchorOffsets);
}

/// Entfernt HTML-Ankertags aus Markdown, behält aber ihren sichtbaren Text.
///
/// Die Funktion wird für die Darstellung verwendet. Tags wie `<a id="..."></a>`
/// sollen nicht als sichtbarer Markdown-Inhalt erscheinen, aber umgebender Text
/// und Inhalte mit geöffnetem `<a name="...">`-Tag müssen erhalten bleiben.
String removeHtmlAnchorTags(String markdown) {
  var hiddenAnchorDepth = 0;
  return markdown.replaceAllMapped(
    RegExp(r'</?a\b[^>]*>', caseSensitive: false),
    (match) {
      final tag = match.group(0)!;
      if (RegExp(r'^</a', caseSensitive: false).hasMatch(tag)) {
        if (hiddenAnchorDepth > 0) {
          hiddenAnchorDepth--;
          return '';
        }
        return tag;
      }
      if (_anchorAttributePattern.hasMatch(tag)) {
        if (!tag.endsWith('/>')) hiddenAnchorDepth++;
        return '';
      }
      return tag;
    },
  );
}

/// Wandelt eine Markdown-Überschrift in einen lesbaren Klartext um.
///
/// Bilder, Links, Formatierungszeichen und Inline-HTML werden entfernt.
String _plainHeading(String heading) => heading
    .replaceAll(RegExp(r'!\[([^\]]*)\]\([^)]+\)'), r'$1')
    .replaceAll(RegExp(r'\[([^\]]+)\]\([^)]+\)'), r'$1')
    .replaceAll(RegExp(r'`+'), '')
    .replaceAll(RegExp(r'[*_~]'), '')
    .replaceAll(RegExp(r'<[^>]*>'), '')
    .trim();

/// Erzeugt einen stabilen, eindeutigen Ankernamen aus einem Überschriftentitel.
String _uniqueSlug(String title, Map<String, int> slugCounts) {
  final base = title
      .toLowerCase()
      .replaceAll(RegExp(r'[^\w\s-]', unicode: true), '')
      .trim()
      .replaceAll(RegExp(r'\s+'), '-');
  final count = slugCounts.update(
    base,
    (value) => value + 1,
    ifAbsent: () => 1,
  );
  return count == 1 ? base : '$base-$count';
}

