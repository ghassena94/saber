/// 🤖 Generated wholely or partially with Claude Code (Claude Opus 5.6)
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/tools/_tool.dart';
import 'package:saber/data/tools/eraser.dart';
import 'package:saber/data/tools/highlighter.dart';
import 'package:saber/data/tools/pen.dart';
import 'package:saber/pages/editor/editor.dart';
import 'package:sbn/tool_id.dart';

import 'utils/test_mock_channel_handlers.dart';

void main() {
  group('Apple Pencil "switch to previous tool"', () {
    Future<EditorState> openEditor(WidgetTester tester, String name) async {
      FlavorConfig.setup();
      FileManager.documentsDirectory =
          '$tmpDir/applePencilPreviousTool/$name/'
          '${FileManager.appRootDirectoryPrefix}';
      stows.lastTool.value = ToolId.fountainPen;

      await tester.pumpWidget(MaterialApp(home: Editor()));
      final state = tester.state<EditorState>(find.byType(Editor));
      addTearDown(state.cancelAutosaveAndMarkSaved);
      return state;
    }

    void doubleTap(EditorState state) =>
        state.performApplePencilGestureAction(.previousTool);

    testWidgets('swaps back and forth between the last two tools', (
      tester,
    ) async {
      final state = await openEditor(tester, 'swap');

      final fountainPen = Pen.fountainPen();
      final highlighter = Highlighter.currentHighlighter;
      state.currentTool = fountainPen;
      state.currentTool = highlighter;

      doubleTap(state);
      expect(state.currentTool, same(fountainPen));

      doubleTap(state);
      expect(state.currentTool, same(highlighter));

      doubleTap(state);
      expect(state.currentTool, same(fountainPen));
    });

    testWidgets('restores the same tool object, keeping its color', (
      tester,
    ) async {
      final state = await openEditor(tester, 'color');

      final redPen = Pen.fountainPen()..color = Colors.red;
      state.currentTool = redPen;
      state.currentTool = Highlighter.currentHighlighter;

      doubleTap(state);
      expect(state.currentTool, same(redPen));
      expect((state.currentTool as Pen).color, Colors.red);
    });

    testWidgets('toggles the eraser when there is no previous tool yet', (
      tester,
    ) async {
      final state = await openEditor(tester, 'fallback');
      final initialTool = state.currentTool;
      expect(initialTool, isA<Pen>());

      doubleTap(state);
      expect(state.currentTool, isA<Eraser>());

      doubleTap(state);
      expect(state.currentTool, same(initialTool));
    });

    testWidgets('never switches back to text editing', (tester) async {
      final state = await openEditor(tester, 'text');

      final fountainPen = Pen.fountainPen();
      state.currentTool = fountainPen;
      state.currentTool = Tool.textEditing;
      state.currentTool = Highlighter.currentHighlighter;

      doubleTap(state);
      expect(state.currentTool, same(fountainPen));
    });

    testWidgets('pen -> text editing -> pen keeps the previous tool', (
      tester,
    ) async {
      final state = await openEditor(tester, 'pen-text-pen');

      final highlighter = Highlighter.currentHighlighter;
      final fountainPen = Pen.fountainPen();
      state.currentTool = highlighter;
      state.currentTool = fountainPen;
      state.currentTool = Tool.textEditing;
      state.currentTool = fountainPen;

      doubleTap(state);
      expect(state.currentTool, same(highlighter));
    });

    testWidgets('pen -> text editing -> pen still falls back to the eraser', (
      tester,
    ) async {
      final state = await openEditor(tester, 'pen-text-pen-fallback');
      final initialTool = state.currentTool;
      expect(initialTool, isA<Pen>());

      state.currentTool = Tool.textEditing;
      state.currentTool = initialTool;

      doubleTap(state);
      expect(state.currentTool, isA<Eraser>());
    });

    testWidgets('remembers the tool used before text editing', (tester) async {
      final state = await openEditor(tester, 'highlighter-text-pen');

      final highlighter = Highlighter.currentHighlighter;
      final fountainPen = Pen.fountainPen();
      state.currentTool = fountainPen;
      state.currentTool = highlighter;
      state.currentTool = Tool.textEditing;
      // Leaving text editing in the toolbar always selects the current pen.
      state.currentTool = fountainPen;

      doubleTap(state);
      expect(state.currentTool, same(highlighter));
    });

    testWidgets('returns to the last tool while editing text', (tester) async {
      final state = await openEditor(tester, 'during-text');

      final fountainPen = Pen.fountainPen();
      state.currentTool = Highlighter.currentHighlighter;
      state.currentTool = fountainPen;
      state.currentTool = Tool.textEditing;

      doubleTap(state);
      expect(state.currentTool, same(fountainPen));
    });

    testWidgets('changing to the same kind of tool keeps the previous tool', (
      tester,
    ) async {
      final state = await openEditor(tester, 'same-kind');

      final highlighter = Highlighter.currentHighlighter;
      state.currentTool = highlighter;
      state.currentTool = Pen.fountainPen();
      // e.g. re-selecting the fountain pen in the toolbar
      state.currentTool = Pen.fountainPen();

      doubleTap(state);
      expect(state.currentTool, same(highlighter));
    });
  });
}
