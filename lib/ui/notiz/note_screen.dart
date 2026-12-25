import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:notiz_app/daten/notizen/note.dart';
import 'package:notiz_app/ui/notiz/editor/note_task_suported.dart';
import 'package:notiz_app/ui/notiz/editor/note_table_editor.dart';
import 'package:notiz_app/core/locales.dart';
import 'package:notiz_app/daten/zustand/app_state.dart';
import 'package:notiz_app/ui/notiz/anhaenge/note_attachment_actions.dart';
import 'package:notiz_app/ui/notiz/anhaenge/note_linked_notes.dart';
import 'package:notiz_app/ui/notiz/appbar/note_appbar_actions.dart';
import 'package:notiz_app/ui/notiz/navigation/note_drawer.dart';
import 'package:notiz_app/ui/notiz/navigation/note_mode_switcher.dart';
import 'package:notiz_app/ui/notiz/ansicht/note_ansicht.dart';
import 'package:notiz_app/ui/notiz/markdown/note_markdown.dart';
import 'package:notiz_app/ui/gemeinsam/suche/note_search_bar.dart';
import 'package:notiz_app/ui/notiz/editor/note_editor.dart';
import 'package:notiz_app/ui/notiz/anhaenge/note_location.dart';

const _compactFooterSectionExtent = 97.0;

/// Bildschirm zum Lesen und Bearbeiten einer Notiz.
///
/// Diese Klasse verwaltet den Notizzustand, die drei Ansichtsmodi, das
/// Speichern und die Navigation zu Überschriften und internen Links.
/// Die eigentliche Darstellung wird an kleinere Widgets delegiert:
///  - `note_ansicht.dart`           – gerenderte Notizansicht
///  - `note_markdown.dart`          – roher Markdown-Editor mit Werkzeugleiste
///  - `note_suported_edit.dart`     – interaktive Aufgabenlisten
///  - `note_search_bar.dart`        – Suche und Treffernavigation
///  - `note_attachment_section.dart` – Anhänge und Anhangaktionen
///  - `note_location_section.dart`  – Standort anzeigen und ändern
///  - `note_relation_section.dart`  – verknüpfte Notizen
///  - `note_drawer.dart`            – Inhaltsverzeichnis
///
/// Drei Modi (`mode`):
///  0 = Ansicht (Markdown gerendert, Listen direkt bearbeitbar)
///  1 = Editor  (wie Ansicht, Text direkt bearbeitbar)
///  2 = Markdown (Rohtext mit Werkzeugleiste)
class NoteScreen extends StatefulWidget {
  final Note note;
  const NoteScreen({super.key, required this.note});
  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  /// Rohtext der Notiz – die einzige Quelle der Wahrheit für den Inhalt.
  late final SearchHighlightTextController c;
  final TextEditingController _searchController = TextEditingController();
  late final AppState s;
  late final TaskEditCtx edit;
  final UndoHistoryController _undo = UndoHistoryController();

  /// Eigene Textfelder für Textabschnitte im Editor-Modus (Modus 1).
  final Map<TextSeg, SearchHighlightTextController> _viewTextControllers = {};
  final Map<TextSeg, FocusNode> _viewFocusNodes = {};
  int? _activeViewCursorOffset;
  final Map<Segment, GlobalKey> _segmentKeys = {};
  final ScrollController _viewScrollController = ScrollController();
  final ScrollController _editorScrollController = ScrollController();

  /// Der Text, in Textabschnitte und Listen zerlegt.
  List<Segment> segs = [];
  int mode = 0;
  bool _searchOpen = false;
  int _currentMatch = -1;

  /// Verzögertes lokales Speichern (600 ms nach der letzten Eingabe).
  Timer? _t;

  @override
  void initState() {
    super.initState();
    s = context.read<AppState>();
    c = SearchHighlightTextController(text: widget.note.content);
    segs = parseDoc(c.text);
    edit = TaskEditCtx(segments: () => segs, reuse: _reuse);
    // Neue, leere Notizen öffnen direkt im Markdown-Editor.
    mode = c.text.trim().isEmpty ? 2 : 0;
    s.onBeforeBackground = _saveNow;
  }

  @override
  void dispose() {
    _t?.cancel();
    if (s.onBeforeBackground == _saveNow) s.onBeforeBackground = null;
    // Lokal sichern, leere neue Notiz verwerfen, sonst sofort zum Server senden.
    s.finishEditing(widget.note, c.text);
    _searchController.dispose();
    for (final controller in _viewTextControllers.values) {
      controller.dispose();
    }
    for (final focusNode in _viewFocusNodes.values) {
      focusNode.dispose();
    }
    _viewScrollController.dispose();
    _editorScrollController.dispose();
    c.dispose();
    _undo.dispose();
    super.dispose();
  }

  /// Speichert den aktuellen Text sofort lokal (z. B. beim Wechsel in den Hintergrund).
  Future<void> _saveNow() {
    _t?.cancel();
    return s.saveContent(widget.note, c.text);
  }

  /// Öffnet nur http, https und mailto; alles andere (intent:, file:, tel: …) wird blockiert.
  Future<void> _openLink(String? href) async {
    final msg = ScaffoldMessenger.of(context);
    final uri = href == null ? null : Uri.tryParse(href.trim());
    if (uri == null ||
        !const {'http', 'https', 'mailto'}.contains(uri.scheme)) {
      msg.showSnackBar(SnackBar(content: Text(tr('link_blocked'))));
      return;
    }
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        msg.showSnackBar(SnackBar(content: Text(tr('link_open_failed'))));
      }
    } catch (_) {
      msg.showSnackBar(SnackBar(content: Text(tr('link_open_failed'))));
    }
  }

  void _openNote(Note note) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => NoteScreen(note: note)));

  void _navigateToOffset(int offset) {
    Navigator.of(context).pop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (mode == 2) {
        _scrollEditorTo(offset);
      } else {
        _scrollViewTo(offset);
      }
    });
  }

  void _closeNoteFromDrawer() {
    Navigator.of(context).pop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    });
  }

  void _handleMarkdownLink(String? href, NoteNavigation navigation) {
    final value = href?.trim();
    if (value != null && value.startsWith('#')) {
      late final String id;
      try {
        id = Uri.decodeComponent(value.substring(1));
      } on FormatException {
        _openLink(href);
        return;
      }
      final offset = navigation.anchorOffsets[id];
      if (offset != null) {
        _scrollViewTo(offset);
        return;
      }
    }
    _openLink(href);
  }

  /// Plant das lokale Speichern des Rohtextes ein.
  void _schedule() {
    _t?.cancel();
    _t = Timer(
      const Duration(milliseconds: 600),
      () => s.saveContent(widget.note, c.text),
    );
    if (mode == 2 && mounted) setState(() {});
  }

  /// Wird nach jeder Änderung an Listen/Textabschnitten aufgerufen:
  /// schreibt die Segmente zurück in den Rohtext und plant das Speichern.
  void _changed() {
    c.text = serializeDoc(segs);
    _currentMatch = -1;
    _schedule();
    if ((_searchOpen || mode == 1) && mounted) setState(() {});
  }

  void _setMode(int m) {
    if (m == mode) return;
    final offset = _currentDocumentOffset();
    _activeViewCursorOffset = null;
    if (m != 2) {
      if (mode == 2) segs = parseDoc(c.text); // aus dem Rohtext neu einlesen
      edit.fresh = null;
      _syncViewTextControllers();
    }
    setState(() => mode = m);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (mode == 2) {
        _scrollEditorTo(offset);
      } else {
        _scrollViewTo(offset);
      }
    });
  }

  /// Gleicht die Textfelder des Editor-Modus mit den aktuellen Segmenten ab.
  void _syncViewTextControllers() {
    final textSegments = segs.whereType<TextSeg>().toSet();
    for (final segment in _viewTextControllers.keys.toList()) {
      if (!textSegments.contains(segment)) {
        _viewTextControllers.remove(segment)?.dispose();
        _viewFocusNodes.remove(segment)?.dispose();
      }
    }
    for (final segment in textSegments) {
      final controller = _viewTextControllers[segment];
      if (controller == null) {
        _viewController(segment);
      } else if (controller.text != segment.text) {
        controller.value = TextEditingValue(
          text: segment.text,
          selection: TextSelection.collapsed(offset: segment.text.length),
        );
      }
    }
  }

  // --- Suche in der Notiz ----------------------------------------------------

  List<TextSelection> get _searchMatches =>
      findSearchMatches(c.text, _searchController.text);

  void _searchChanged(String value) {
    _setSearchQuery(value);
    setState(() => _currentMatch = -1);
    if (value.trim().isNotEmpty) _navigateSearch(1);
  }

  void _setSearchQuery(String value) {
    c.searchQuery = value;
    for (final controller in _viewTextControllers.values) {
      controller.searchQuery = value;
    }
  }

  void _clearSearchText() {
    _searchController.clear();
    _searchChanged('');
  }

  void _toggleSearch() {
    if (_searchOpen) {
      _searchController.clear();
      _setSearchQuery('');
      setState(() {
        _searchOpen = false;
        _currentMatch = -1;
      });
      return;
    }
    setState(() => _searchOpen = true);
  }

  /// Springt zum nächsten (`direction > 0`) oder vorherigen Treffer.
  void _navigateSearch(int direction) {
    final matches = _searchMatches;
    if (matches.isEmpty) {
      setState(() => _currentMatch = -1);
      return;
    }
    setState(() {
      if (direction > 0) {
        _currentMatch = (_currentMatch + 1) % matches.length;
      } else {
        _currentMatch = _currentMatch <= 0
            ? matches.length - 1
            : _currentMatch - 1;
      }
    });

    final match = matches[_currentMatch];
    if (mode == 2) {
      c.selection = match;
      _scrollEditorTo(match.start);
    } else {
      _scrollViewTo(match.start);
    }
  }

  /// Markdown-Modus: Zeilenposition des Treffers berechnen und dorthin scrollen.
  void _scrollEditorTo(int charOffset) {
    if (!_editorScrollController.hasClients) return;
    final painter = TextPainter(
      text: TextSpan(
        text: c.text,
        style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: MediaQuery.sizeOf(context).width - 24);
    final dy = painter
        .getOffsetForCaret(TextPosition(offset: charOffset), Rect.zero)
        .dy;
    painter.dispose();
    final position = _editorScrollController.position;
    final target = (dy - position.viewportDimension * 0.3)
        .clamp(0.0, position.maxScrollExtent)
        .toDouble();
    _editorScrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  int _currentDocumentOffset() {
    if (mode == 2) return _editorDocumentOffset();
    if (!_viewScrollController.hasClients || segs.isEmpty) return 0;

    final position = _viewScrollController.position;
    final targetY = position.pixels + position.viewportDimension * 0.3;
    var sourceOffset = 0;
    Segment? nearestSegment;
    var nearestStart = 0;
    var nearestLength = 0;
    var nearestDistance = double.infinity;
    var nearestFraction = 0.0;

    for (final segment in segs) {
      final length = serializeDoc([segment]).length;
      final box = _segmentKeys[segment]?.currentContext?.findRenderObject();
      if (box is RenderBox && box.attached) {
        final start = RenderAbstractViewport.of(box)
            .getOffsetToReveal(box, 0.0)
            .offset;
        final end = start + box.size.height;
        final distance = targetY < start
            ? start - targetY
            : targetY > end
            ? targetY - end
            : 0.0;
        if (distance < nearestDistance) {
          nearestDistance = distance;
          nearestSegment = segment;
          nearestStart = sourceOffset;
          nearestLength = length;
          nearestFraction = box.size.height == 0
              ? 0
              : ((targetY - start) / box.size.height).clamp(0.0, 1.0);
        }
      }
      sourceOffset += length + 1;
    }

    if (nearestSegment == null) return 0;
    return (nearestStart + nearestLength * nearestFraction)
        .round()
        .clamp(0, c.text.length)
        .toInt();
  }

  int _editorDocumentOffset() {
    if (!_editorScrollController.hasClients || c.text.isEmpty) return 0;
    final painter = TextPainter(
      text: TextSpan(
        text: c.text,
        style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: MediaQuery.sizeOf(context).width - 24);
    final position = _editorScrollController.position;
    final textPosition = painter.getPositionForOffset(
      Offset(0, position.pixels + position.viewportDimension * 0.3),
    );
    painter.dispose();
    return textPosition.offset.clamp(0, c.text.length).toInt();
  }

  /// Ansicht/Editor: Segment des Treffers finden und anteilig darin scrollen.
  void _scrollViewTo(int charOffset, {bool retry = true}) {
    if (!_viewScrollController.hasClients) return;
    var offset = 0;
    Segment? target;
    var segStart = 0;
    var segLength = 0;
    for (final segment in segs) {
      final length = serializeDoc([segment]).length;
      if (charOffset >= offset && charOffset < offset + length + 1) {
        target = segment;
        segStart = offset;
        segLength = length;
        break;
      }
      offset += length + 1;
    }

    final position = _viewScrollController.position;
    final box = target == null
        ? null
        : _segmentKeys[target]?.currentContext?.findRenderObject();

    if (box is! RenderBox || !box.attached) {
      // Segment ist noch nicht gebaut (weit unten): grob hinspringen, dann erneut versuchen.
      final total = c.text.isEmpty ? 1 : c.text.length;
      _viewScrollController.jumpTo(
        (position.maxScrollExtent * charOffset / total)
            .clamp(0.0, position.maxScrollExtent)
            .toDouble(),
      );
      if (retry) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _scrollViewTo(charOffset, retry: false);
        });
      }
      return;
    }

    final fraction = segLength == 0
        ? 0.0
        : ((charOffset - segStart) / segLength).clamp(0.0, 1.0);
    final reveal = RenderAbstractViewport.of(box)
        .getOffsetToReveal(box, 0.0)
        .offset;
    final goal =
        (reveal + box.size.height * fraction - position.viewportDimension * 0.3)
            .clamp(position.minScrollExtent, position.maxScrollExtent)
            .toDouble();
    _viewScrollController.animateTo(
      goal,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  // --- Textabschnitte und Listen in der Ansicht --------------------------------

  SearchHighlightTextController _viewController(TextSeg segment) =>
      _viewTextControllers.putIfAbsent(segment, () {
        final focusNode = _viewFocusNode(segment);
        final controller = SearchHighlightTextController(
          text: segment.text,
          searchQuery: _searchController.text,
        );
        controller.addListener(() {
          if (focusNode.hasFocus) _captureViewCursor(segment);
        });
        return controller;
      });

  FocusNode _viewFocusNode(TextSeg segment) =>
      _viewFocusNodes.putIfAbsent(segment, () {
        final focusNode = FocusNode();
        focusNode.addListener(() {
          if (focusNode.hasFocus) _captureViewCursor(segment);
        });
        return focusNode;
      });

  void _captureViewCursor(TextSeg segment) {
    final controller = _viewTextControllers[segment];
    if (controller == null || !controller.selection.isValid) return;
    var offset = 0;
    for (final current in segs) {
      if (identical(current, segment)) {
        _activeViewCursorOffset =
            offset +
            controller.selection.extentOffset
                .clamp(0, segment.text.length)
                .toInt();
        return;
      }
      offset += serializeDoc([current]).length + 1;
    }
  }

  void _viewTextChanged(TextSeg segment, String value) {
    segment.text = value;
    _changed();
  }

  /// Neuer Eintrag ist ein Duplikat: bestehenden Eintrag wieder öffnen, neuen verwerfen.
  void _reuse(Task fresh, Task existing) {
    setState(() {
      for (final sg in segs) {
        if (sg is TaskSeg) removeTask(sg.roots, fresh);
      }
      reopenTask(segs, existing);
      edit.fresh = null;
    });
    FocusManager.instance.primaryFocus?.unfocus();
    _changed();
  }

  /// Fügt einen Eintrag am aktiven Cursor ein, andernfalls ans Notizende.
  void _addListItem(TaskListType type, {int? insertionOffset}) {
    if (!s.assistedEditingEnabled) return;
    if (insertionOffset != null) {
      final inserted = insertListMarkerAtOffset(c.text, insertionOffset, type);
      c.value = TextEditingValue(
        text: inserted.text,
        selection: TextSelection.collapsed(offset: inserted.cursorOffset),
      );
      _activeViewCursorOffset = inserted.cursorOffset;
      segs = parseDoc(c.text);
      edit.fresh = null;
      _syncViewTextControllers();
      _currentMatch = -1;
      _schedule();
      setState(() {});
      return;
    }

    final t = Task('');
    setState(() {
      if (segs.isNotEmpty &&
          segs.last is TaskSeg &&
          (segs.last as TaskSeg).type == type) {
        (segs.last as TaskSeg).roots.add(t);
      } else {
        segs.add(TaskSeg([t], type: type));
      }
      edit.fresh = t;
    });
    _changed();
  }

  int? _focusedViewDocumentOffset() {
    final focusedField = FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>();
    if (focusedField != null) {
      final controller = focusedField.widget.controller;
      final selection = controller.selection;
      if (selection.isValid) {
        var documentOffset = 0;
        for (final segment in segs) {
          final length = serializeDoc([segment]).length;
          if (segment is TextSeg &&
              identical(_viewTextControllers[segment], controller)) {
            return documentOffset +
                selection.extentOffset.clamp(0, segment.text.length).toInt();
          }
          documentOffset += length + 1;
        }
      }
    }
    return _activeViewCursorOffset;
  }

  // --- „+“-Menü ----------------------------------------------------------------

  Future<void> _showAddMenu() async {
    final insertionOffset = mode == 1 ? _focusedViewDocumentOffset() : null;
    final action = await showNoteAddMenu(
      context,
      assistedEditingEnabled: s.assistedEditingEnabled,
    );
    if (action == null || !mounted) return;
    final media = NoteMediaActions(state: s, note: widget.note);
    switch (action) {
      case NoteAddAction.task:
        _addListItem(TaskListType.task, insertionOffset: insertionOffset);
      case NoteAddAction.bullet:
        _addListItem(TaskListType.bullet, insertionOffset: insertionOffset);
      case NoteAddAction.numbered:
        _addListItem(TaskListType.numbered, insertionOffset: insertionOffset);
      case NoteAddAction.table:
        final updated = await showNoteTableEditor(
          context,
          c.text,
          insertionOffset: insertionOffset,
        );
        if (updated != null && mounted && updated != c.text) {
          c.text = updated;
          segs = parseDoc(updated);
          _syncViewTextControllers();
          _activeViewCursorOffset = insertionOffset;
          _schedule();
          setState(() {});
        }
      case NoteAddAction.file:
        await media.pickFile(context);
      case NoteAddAction.image:
        await media.pickImage(context, ImageSource.gallery);
      case NoteAddAction.camera:
        await media.pickImage(context, ImageSource.camera);
      case NoteAddAction.drawing:
        await media.drawImage(context);
      case NoteAddAction.markImage:
        await media.markImage(context);
      case NoteAddAction.audio:
        await media.recordAudio(context);
      case NoteAddAction.location:
        await addCurrentLocation(context, s, widget.note);
      case NoteAddAction.mapLocation:
        await addLocationFromMap(context, s, widget.note);
      case NoteAddAction.memoReference:
        await addMemoReference(context, s, widget.note);
    }
  }

  // --- Inhalt --------------------------------------------------------------------

  Widget _body(
    bool blockMarkdownImages,
    NoteNavigation navigation,
    bool keyboardVisible,
  ) {
    if (mode != 2) {
      return NoteViewBody(
        note: widget.note,
        segments: segs,
        segmentKeys: _segmentKeys,
        scrollController: _viewScrollController,
        editing: mode == 1,
        textControllerFor: _viewController,
        textFocusNodeFor: _viewFocusNode,
        onCursorChanged: (offset) => _activeViewCursorOffset = offset,
        onTextChanged: _viewTextChanged,
        onLinkTap: (href) => _handleMarkdownLink(href, navigation),
        edit: edit,
        onChanged: _changed,
        assistedEditingEnabled: s.assistedEditingEnabled,
        blockMarkdownImages: blockMarkdownImages,
        onOpenLink: _openLink,
        onOpenNote: _openNote,
        searchQuery: _searchController.text,
        keyboardVisible: keyboardVisible,
      );
    }
    return NoteMarkdownBody(
      note: widget.note,
      controller: c,
      undoController: _undo,
      scrollController: _editorScrollController,
      assistedEditingEnabled: s.assistedEditingEnabled,
      onChanged: _schedule,
      onOpenLink: _openLink,
      onOpenNote: _openNote,
      keyboardVisible: keyboardVisible,
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final blockMarkdownImages = app.blockMarkdownImages;
    final navigation = buildNoteNavigation(c.text);
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    final hasCompactAttachments =
        !keyboardVisible &&
        (widget.note.attachments.isNotEmpty ||
            widget.note.pendingAttachments.isNotEmpty ||
            widget.note.location != null);
    final hasCompactMemoLinks =
        !keyboardVisible &&
        widget.note.relations.any((relation) {
          if (relation.type != 'REFERENCE') return false;
          final memoId = relation.otherMemoId(widget.note.id);
          return memoId != null &&
              memoId.isNotEmpty &&
              memoId != widget.note.id;
        });
    final compactFooterHeight =
        (hasCompactAttachments ? _compactFooterSectionExtent : 0.0) +
        (hasCompactMemoLinks ? _compactFooterSectionExtent : 0.0);
    final matchCount = _searchOpen ? _searchMatches.length : 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note.isLocal ? tr('new_note') : tr('note')),
        actions: [
          IconButton(
            tooltip: _searchOpen ? tr('close_search') : tr('search_in_note'),
            icon: Icon(_searchOpen ? Icons.close : Icons.search),
            onPressed: _toggleSearch,
          ),
          NoteVisibilityMenu(note: widget.note),
          NoteWidgetToggle(note: widget.note),
          NoteOverflowMenu(note: widget.note),
        ],
      ),
      body: Column(
        children: [
          NoteModeSwitch(mode: mode, onChanged: _setMode),
          if (_searchOpen)
            NoteSearchBar(
              controller: _searchController,
              matchCount: matchCount,
              currentMatch: _currentMatch,
              onChanged: _searchChanged,
              onClear: _clearSearchText,
              onPrevious: () => _navigateSearch(-1),
              onNext: () => _navigateSearch(1),
            ),
          Expanded(
            child: _body(blockMarkdownImages, navigation, keyboardVisible),
          ),
        ],
      ),
      drawer: navigation.entries.isEmpty
          ? null
          : NoteContentsDrawer(
              navigation: navigation,
              onClose: _closeNoteFromDrawer,
              onSelect: _navigateToOffset,
            ),
      floatingActionButton: mode != 2
          ? Padding(
              padding: EdgeInsets.only(bottom: compactFooterHeight),
              child: FloatingActionButton(
                onPressed: _showAddMenu,
                tooltip: tr('add_entry_tooltip'),
                child: const Icon(Icons.add),
              ),
            )
          : null,
    );
  }
}
