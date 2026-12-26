import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/core/widgets/semantic_button.dart';
import 'package:phonix/features/learn/view/widgets/aspect_preview_button.dart';
import 'package:phonix/theme/app_colors.dart';

Widget _wrap(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: Scaffold(body: Center(child: child)),
    );

Widget _button({
  String aspectTitle = 'Rhyming Games',
  bool isPlaying = false,
  Color color = AppColors.phase1,
  Color foregroundColor = AppColors.phase1OnLight,
  VoidCallback? onPressed,
}) =>
    AspectPreviewButton(
      aspectTitle: aspectTitle,
      isPlaying: isPlaying,
      color: color,
      foregroundColor: foregroundColor,
      onPressed: onPressed ?? () {},
    );

/// The 44×44 circle the icon sits on — the only `Container` in the subtree
/// with those constraints, so this does not match `SemanticButton`'s own
/// focus-outline `Container`.
Container _circle(WidgetTester tester) => tester.widget<Container>(
      find.descendant(
        of: find.byType(AspectPreviewButton),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.constraints?.maxWidth == 44 &&
              w.constraints?.maxHeight == 44,
        ),
      ),
    );

void main() {
  group('AspectPreviewButton', () {
    testWidgets('shows a play icon when idle', (tester) async {
      await tester.pumpWidget(_wrap(_button()));

      expect(find.byIcon(CupertinoIcons.play_fill), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.stop_fill), findsNothing);
    });

    testWidgets('shows a stop icon while playing', (tester) async {
      await tester.pumpWidget(_wrap(_button(isPlaying: true)));

      expect(find.byIcon(CupertinoIcons.stop_fill), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.play_fill), findsNothing);
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      int taps = 0;
      await tester.pumpWidget(_wrap(_button(onPressed: () => taps++)));

      await tester.tap(find.byType(AspectPreviewButton));

      expect(taps, 1);
    });

    testWidgets('names the aspect in its play label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_wrap(_button(aspectTitle: 'Rhyming Games')));

      expect(
        tester.getSemantics(find.byType(AspectPreviewButton)),
        isSemantics(
          isButton: true,
          hasTapAction: true,
          label: 'Play preview sound for Rhyming Games',
        ),
      );

      handle.dispose();
    });

    testWidgets('drops the aspect name from the stop label: only one clip '
        'plays at a time, so "Stop preview sound" is unambiguous',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(_button(aspectTitle: 'Rhyming Games', isPlaying: true)),
      );

      expect(
        tester.getSemantics(find.byType(AspectPreviewButton)),
        isSemantics(
          isButton: true,
          hasTapAction: true,
          label: 'Stop preview sound',
        ),
      );

      handle.dispose();
    });

    testWidgets('activates from the keyboard on Space', (tester) async {
      int taps = 0;
      await tester.pumpWidget(_wrap(_button(onPressed: () => taps++)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets(
        'uses the supplied colour pair: the accent at 12% behind a '
        'foregroundColor icon', (tester) async {
      const color = AppColors.phase3;
      await tester.pumpWidget(
        _wrap(_button(
          color: color,
          foregroundColor: AppColors.phase3OnLight,
        )),
      );

      final decoration = _circle(tester).decoration as BoxDecoration;
      expect(decoration.color, color.withValues(alpha: 0.12));
      expect(decoration.shape, BoxShape.circle);

      final icon = tester.widget<Icon>(find.byIcon(CupertinoIcons.play_fill));
      expect(icon.color, AppColors.phase3OnLight);
      expect(icon.size, 18);
    });

    testWidgets('is a 44×44 tap target — the Apple minimum', (tester) async {
      await tester.pumpWidget(_wrap(_button()));

      final size = tester.getSize(find.byType(AspectPreviewButton));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    });

    testWidgets('rounds its focus outline to a circle', (tester) async {
      await tester.pumpWidget(_wrap(_button()));

      final button = tester.widget<SemanticButton>(find.byType(SemanticButton));
      expect(button.borderRadius, BorderRadius.circular(22));
    });
  });
}
