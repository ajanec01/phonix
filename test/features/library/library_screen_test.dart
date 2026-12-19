@TestOn('vm')
library;

import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phonix/core/widgets/semantic_button.dart';
import 'package:phonix/features/learn/view/screens/credits_screen.dart';
import 'package:phonix/features/library/library_screen.dart';
import 'package:phonix/theme/app_colors.dart';

Widget _wrap({Brightness brightness = Brightness.light}) => MaterialApp(
  theme: ThemeData(brightness: brightness),
  home: const LibraryScreen(),
);

void main() {
  group('LibraryScreen', () {
    testWidgets('offers a way into the audio credits', (tester) async {
      await tester.pumpWidget(_wrap());

      expect(find.text('Library'), findsWidgets);
      expect(
        find.widgetWithText(SemanticButton, 'Audio credits'),
        findsOneWidget,
      );
      expect(
        find.text('The sounds used in this app, and who made them'),
        findsOneWidget,
      );
      expect(find.byIcon(CupertinoIcons.music_note_list), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.chevron_right), findsOneWidget);
    });

    testWidgets('tapping it opens the credits screen', (tester) async {
      await tester.pumpWidget(_wrap());

      await tester.tap(find.byType(SemanticButton));
      await tester.pumpAndSettle();

      expect(find.byType(CreditsScreen), findsOneWidget);
      expect(find.byType(LibraryScreen), findsNothing);
    });

    testWidgets('a keyboard user can open it without a pointer', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap());

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(
        find.byType(CreditsScreen),
        findsOneWidget,
        reason:
            'CLAUDE.md -> Accessibility: every interactive element must '
            'support keyboard and switch navigation',
      );
    });

    testWidgets('is announced as a button, with a hint', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_wrap());

      final data = tester
          .getSemantics(find.byType(SemanticButton))
          .getSemanticsData();
      expect(data.label, 'Audio credits');
      expect(
        data.hint,
        'Opens the list of sounds used in this app and who made them',
      );
      expect(data.flagsCollection.isButton, isTrue);

      handle.dispose();
    });
  });

  group('colours', () {
    BoxDecoration cardOf(WidgetTester tester) =>
        tester
                .widget<Container>(
                  find
                      .descendant(
                        of: find.byType(SemanticButton),
                        matching: find.byType(Container),
                      )
                      .last,
                )
                .decoration!
            as BoxDecoration;

    testWidgets('light mode uses the light AppColors tokens', (tester) async {
      await tester.pumpWidget(_wrap());

      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        AppColors.surfaceContainerLow,
      );
      final card = cardOf(tester);
      expect(card.color, AppColors.surfaceContainerLowest);
      expect((card.border! as Border).top.color, AppColors.outlineVariant);
      expect(
        tester.widget<Text>(find.text('Audio credits')).style!.color,
        AppColors.onSurface,
      );
      expect(
        tester
            .widget<Text>(
              find.text('The sounds used in this app, and who made them'),
            )
            .style!
            .color,
        AppColors.onSurfaceVariant,
      );
      expect(
        tester.widget<Icon>(find.byIcon(CupertinoIcons.music_note_list)).color,
        AppColors.onSurface,
      );
      expect(
        tester.widget<Icon>(find.byIcon(CupertinoIcons.chevron_right)).color,
        AppColors.onSurfaceVariant,
      );
    });

    testWidgets('dark mode uses the dark AppColors tokens', (tester) async {
      await tester.pumpWidget(_wrap(brightness: Brightness.dark));

      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        AppColors.surfaceContainerLowDark,
      );
      final card = cardOf(tester);
      expect(card.color, AppColors.surfaceContainerLowestDark);
      expect((card.border! as Border).top.color, AppColors.outlineVariantDark);
      expect(
        tester.widget<Text>(find.text('Audio credits')).style!.color,
        AppColors.onSurfaceDark,
      );
      expect(
        tester
            .widget<Text>(
              find.text('The sounds used in this app, and who made them'),
            )
            .style!
            .color,
        AppColors.onSurfaceVariantDark,
      );
      expect(
        tester.widget<Icon>(find.byIcon(CupertinoIcons.music_note_list)).color,
        AppColors.onSurfaceDark,
      );
      expect(
        tester.widget<Icon>(find.byIcon(CupertinoIcons.chevron_right)).color,
        AppColors.onSurfaceVariantDark,
      );
    });
  });

  group('layering', () {
    test('the screen imports no repository or service', () {
      final source = File('lib/features/library/library_screen.dart')
          .readAsStringSync();

      expect(
        RegExp('''import ['"][^'"]*/data/''').hasMatch(source),
        isFalse,
        reason:
            'CLAUDE.md -> Never: import repositories or services directly in '
            'a View',
      );
    });
  });
}
