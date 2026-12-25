import 'package:flutter_test/flutter_test.dart';
import 'package:notiz_app/ui/notiz/editor/note_task_suported.dart';

void main() {
  test('parses nested task lists with CRLF line endings', () {
    const markdown = '# Tasks\r\n- [ ] Parent\r\n  - [x] Child\r\n- [ ] Next';

    final segments = parseDoc(markdown);
    final taskSegment = segments.whereType<TaskSeg>().single;

    expect(taskSegment.roots, hasLength(2));
    expect(taskSegment.roots.first.text, 'Parent');
    expect(taskSegment.roots.first.children.single.text, 'Child');
    expect(taskSegment.roots.first.children.single.done, isTrue);
  });

  test('toggleTask updates children and parent', () {
    final child = Task('Child', done: true);
    final parent = Task('Parent', children: [child]);
    final roots = [parent];

    toggleTask(roots, child);
    expect(child.done, isFalse);
    expect(parent.done, isFalse);

    toggleTask(roots, child);
    expect(child.done, isTrue);
    expect(parent.done, isTrue);
  });

  test('serializeDoc round trips task hierarchy', () {
    final parent = Task('Parent', children: [Task('Child', done: true)]);
    final segments = [
      TaskSeg([parent]),
    ];

    expect(serializeDoc(segments), '- [ ] Parent\n  - [x] Child');
  });

  test('inserts list markers on the cursor line', () {
    final inserted = insertListMarkerAtOffset(
      'Vorher\nEintrag',
      'Vorher\nEin'.length,
      TaskListType.bullet,
    );

    expect(inserted.text, 'Vorher\n- Eintrag');
    expect(inserted.cursorOffset, 'Vorher\n- '.length);
  });

  test('removeTask finds nested task', () {
    final child = Task('Child');
    final parent = Task('Parent', children: [child]);

    expect(removeTask([parent].toList(), child), isTrue);
    expect(parent.children, isEmpty);
  });
}
