import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/core/widgets/semantic_button.dart';
import 'package:phonix/features/learn/domain/model/aspect.dart';
import 'package:phonix/features/learn/view/screens/aspect_screen.dart';
import 'package:phonix/features/learn/view/widgets/aspect_card.dart';
import 'package:phonix/theme/app_colors.dart';

class _RecordingNavigatorObserver extends NavigatorObserver {
  final List<Route<dynamic>> pushed = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushed.add(route);
  }
}

Aspect _aspect({
  String iconKey = 'ear',
  String title = 'Listening Walk',
  String description = 'Tune into sounds around you.',
  String activityLabel = 'Activity',
}) =>
    Aspect(
      number: 1,
      title: title,
      description: description,
      activityLabel: activityLabel,
      iconKey: iconKey,
      parentGuide: 'guide',
    );

Widget _wrap(Widget child,
        {NavigatorObserver? observer,
        Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      navigatorObservers: observer == null ? const [] : [observer],
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );

void main() {
  group('AspectCard', () {
    testWidgets('renders title, description, and activity label',
        (tester) async {
      final aspect = _aspect();
      await tester.pumpWidget(
        _wrap(AspectCard(
          aspect: aspect,
          color: AppColors.phase1,
          foregroundColor: AppColors.phase1OnLight,
        )),
      );

      expect(find.text(aspect.title), findsOneWidget);
      expect(find.text(aspect.description), findsOneWidget);
      expect(find.text(aspect.activityLabel), findsOneWidget);
    });

    testWidgets('icon box background is supplied color at 12% opacity',
        (tester) async {
      const color = AppColors.phase3;
      await tester.pumpWidget(
        _wrap(AspectCard(
          aspect: _aspect(),
          color: color,
          foregroundColor: AppColors.phase3OnLight,
        )),
      );

      final expectedColor = color.withValues(alpha: 0.12);
      final iconBox = tester.widget<Container>(
        find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.constraints?.maxWidth == 42 &&
              w.constraints?.maxHeight == 42,
        ),
      );
      final decoration = iconBox.decoration as BoxDecoration;
      expect(decoration.color, equals(expectedColor));
    });

    testWidgets('renders Icon for iconKey "ear"', (tester) async {
      await tester.pumpWidget(
        _wrap(
          AspectCard(
            aspect: _aspect(iconKey: 'ear'),
            color: AppColors.phase1,
            foregroundColor: AppColors.phase1OnLight,
          ),
        ),
      );

      final icon = tester.widget<Icon>(
        find.descendant(
          of: find.byType(AspectCard),
          matching: find.byIcon(CupertinoIcons.ear),
        ),
      );
      expect(icon.icon, CupertinoIcons.ear);
    });

    testWidgets('renders Icon for iconKey "music_note"', (tester) async {
      await tester.pumpWidget(
        _wrap(
          AspectCard(
            aspect: _aspect(iconKey: 'music_note'),
            color: AppColors.phase2,
            foregroundColor: AppColors.phase2OnLight,
          ),
        ),
      );

      final icon = tester.widget<Icon>(
        find.descendant(
          of: find.byType(AspectCard),
          matching: find.byIcon(CupertinoIcons.music_note),
        ),
      );
      expect(icon.icon, CupertinoIcons.music_note);
    });

    testWidgets(
        'activity icon is painted with the supplied foregroundColor (phaseNOnLight)',
        (tester) async {
      await tester.pumpWidget(
        _wrap(AspectCard(
          aspect: _aspect(iconKey: 'ear'),
          color: AppColors.phase1,
          foregroundColor: AppColors.phase1OnLight,
        )),
      );

      final icon = tester.widget<Icon>(
        find.descendant(
          of: find.byType(AspectCard),
          matching: find.byIcon(CupertinoIcons.ear),
        ),
      );
      expect(icon.color, equals(AppColors.phase1OnLight));
    });

    testWidgets(
        'activity tag label text uses foregroundColor (phaseNOnLight), not the surface color',
        (tester) async {
      const activityLabel = 'Game';
      await tester.pumpWidget(
        _wrap(
          AspectCard(
            aspect: _aspect(activityLabel: activityLabel),
            color: AppColors.phase4,
            foregroundColor: AppColors.phase4OnLight,
          ),
        ),
      );

      final text = tester.widget<Text>(find.text(activityLabel));
      expect(text.style?.color, equals(AppColors.phase4OnLight));
    });

    testWidgets(
        'tapping pushes a CupertinoPageRoute to AspectScreen with both color params',
        (tester) async {
      final aspect = _aspect();
      const color = AppColors.phase1;
      const fg = AppColors.phase1OnLight;
      final observer = _RecordingNavigatorObserver();
      await tester.pumpWidget(
        _wrap(
          AspectCard(aspect: aspect, color: color, foregroundColor: fg),
          observer: observer,
        ),
      );

      await tester.tap(find.byType(AspectCard));

      final routes = observer.pushed.whereType<CupertinoPageRoute>().toList();
      expect(routes, hasLength(1));

      final context = tester.element(find.byType(MaterialApp));
      final built = routes.single.builder(context);
      expect(built, isA<AspectScreen>());
      final screen = built as AspectScreen;
      expect(screen.aspect, same(aspect));
      expect(screen.color, equals(color));
      expect(screen.foregroundColor, equals(fg));
    });

    testWidgets(
        'Brightness.dark: card uses surfaceContainerLowestDark and outlineVariantDark border',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          AspectCard(
            aspect: _aspect(),
            color: AppColors.phase1,
            foregroundColor: AppColors.phase1OnLight,
          ),
          brightness: Brightness.dark,
        ),
      );

      final outerContainer = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(AspectCard),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = outerContainer.decoration as BoxDecoration;
      expect(decoration.color, AppColors.surfaceContainerLowestDark);
      expect((decoration.border as Border).top.color,
          AppColors.outlineVariantDark);

      final chevron = tester.widget<Icon>(
        find.descendant(
          of: find.byType(AspectCard),
          matching: find.byIcon(CupertinoIcons.chevron_right),
        ),
      );
      expect(chevron.color, AppColors.onSurfaceVariantDark);
    });

    testWidgets(
        'Semantics node is a button with a tap action and merges title, activity label, and description',
        (tester) async {
      final handle = tester.ensureSemantics();
      final aspect = _aspect(
        title: 'Rhyming Games',
        description: 'Play with rhymes.',
        activityLabel: 'Game',
      );
      await tester.pumpWidget(
        _wrap(AspectCard(
          aspect: aspect,
          color: AppColors.phase1,
          foregroundColor: AppColors.phase1OnLight,
        )),
      );

      // The navigate region, not the card root: the preview control is a
      // sibling of it, so the card itself no longer carries the node.
      final node = tester.getSemantics(find.text(aspect.title));
      final data = node.getSemanticsData();
      expect(
        node,
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(data.label, contains(aspect.title));
      expect(data.label, contains(aspect.activityLabel));
      expect(data.label, contains(aspect.description));

      handle.dispose();
    });
  });

  group('AspectCard preview control', () {
    testWidgets('is absent when onPlayPressed is null', (tester) async {
      await tester.pumpWidget(
        _wrap(AspectCard(
          aspect: _aspect(),
          color: AppColors.phase1,
          foregroundColor: AppColors.phase1OnLight,
        )),
      );

      expect(find.byType(SemanticButton), findsNothing);
      expect(find.byIcon(CupertinoIcons.play_fill), findsNothing);
      expect(find.byIcon(CupertinoIcons.stop_fill), findsNothing);
    });

    testWidgets('shows a play icon and calls onPlayPressed when tapped',
        (tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _wrap(AspectCard(
          aspect: _aspect(),
          color: AppColors.phase1,
          foregroundColor: AppColors.phase1OnLight,
          onPlayPressed: () => taps++,
        )),
      );

      expect(find.byIcon(CupertinoIcons.play_fill), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.stop_fill), findsNothing);

      await tester.tap(find.byType(SemanticButton));

      expect(taps, 1);
    });

    testWidgets('shows a stop icon while this aspect is playing',
        (tester) async {
      await tester.pumpWidget(
        _wrap(AspectCard(
          aspect: _aspect(),
          color: AppColors.phase1,
          foregroundColor: AppColors.phase1OnLight,
          isPlaying: true,
          onPlayPressed: () {},
        )),
      );

      expect(find.byIcon(CupertinoIcons.stop_fill), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.play_fill), findsNothing);
    });

    testWidgets('is a button labelled for the aspect it previews',
        (tester) async {
      final handle = tester.ensureSemantics();
      final aspect = _aspect(title: 'Rhyming Games');
      await tester.pumpWidget(
        _wrap(AspectCard(
          aspect: aspect,
          color: AppColors.phase1,
          foregroundColor: AppColors.phase1OnLight,
          onPlayPressed: () {},
        )),
      );

      expect(
        tester.getSemantics(find.byType(SemanticButton)),
        isSemantics(
          isButton: true,
          hasTapAction: true,
          label: 'Play preview sound for Rhyming Games',
        ),
      );

      handle.dispose();
    });

    testWidgets('is labelled "Stop preview sound" while playing',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(AspectCard(
          aspect: _aspect(),
          color: AppColors.phase1,
          foregroundColor: AppColors.phase1OnLight,
          isPlaying: true,
          onPlayPressed: () {},
        )),
      );

      expect(
        tester.getSemantics(find.byType(SemanticButton)),
        isSemantics(
          isButton: true,
          hasTapAction: true,
          label: 'Stop preview sound',
        ),
      );

      handle.dispose();
    });

    testWidgets(
        'is a sibling of the navigate region: it does not navigate, and the '
        'card node does not absorb its label', (tester) async {
      final handle = tester.ensureSemantics();
      final aspect = _aspect(title: 'Rhyming Games');
      final observer = _RecordingNavigatorObserver();
      await tester.pumpWidget(
        _wrap(
          AspectCard(
            aspect: aspect,
            color: AppColors.phase1,
            foregroundColor: AppColors.phase1OnLight,
            onPlayPressed: () {},
          ),
          observer: observer,
        ),
      );

      await tester.tap(find.byType(SemanticButton));
      await tester.pumpAndSettle();

      expect(observer.pushed.whereType<CupertinoPageRoute>(), isEmpty);

      final cardNode = tester.getSemantics(find.text(aspect.title));
      expect(cardNode.getSemanticsData().label, isNot(contains('preview')));

      handle.dispose();
    });

    testWidgets('tapping the card body still navigates when a preview button '
        'is shown', (tester) async {
      final observer = _RecordingNavigatorObserver();
      await tester.pumpWidget(
        _wrap(
          AspectCard(
            aspect: _aspect(),
            color: AppColors.phase1,
            foregroundColor: AppColors.phase1OnLight,
            onPlayPressed: () {},
          ),
          observer: observer,
        ),
      );

      await tester.tap(find.text('Listening Walk'));
      await tester.pumpAndSettle();

      expect(observer.pushed.whereType<CupertinoPageRoute>(), hasLength(1));
    });

    testWidgets(
        'uses the card colour pair: supplied color at 12% behind a '
        'foregroundColor icon', (tester) async {
      const color = AppColors.phase3;
      await tester.pumpWidget(
        _wrap(AspectCard(
          aspect: _aspect(),
          color: color,
          foregroundColor: AppColors.phase3OnLight,
          onPlayPressed: () {},
        )),
      );

      final button = tester.widget<Container>(
        find.descendant(
          of: find.byType(SemanticButton),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.constraints?.maxWidth == 44 &&
                w.constraints?.maxHeight == 44,
          ),
        ),
      );
      final decoration = button.decoration as BoxDecoration;
      expect(decoration.color, color.withValues(alpha: 0.12));
      expect(decoration.shape, BoxShape.circle);

      final icon = tester.widget<Icon>(find.byIcon(CupertinoIcons.play_fill));
      expect(icon.color, AppColors.phase3OnLight);
    });

    testWidgets('the chevron stays the outermost trailing element',
        (tester) async {
      // Apple puts the disclosure chevron last and any row-level accessory
      // button to its left, so a card with a preview reads "… ▶ ›".
      await tester.pumpWidget(
        _wrap(AspectCard(
          aspect: _aspect(),
          color: AppColors.phase1,
          foregroundColor: AppColors.phase1OnLight,
          onPlayPressed: () {},
        )),
      );

      final chevronX =
          tester.getCenter(find.byIcon(CupertinoIcons.chevron_right)).dx;
      final buttonX = tester.getCenter(find.byType(SemanticButton)).dx;
      expect(chevronX, greaterThan(buttonX));
    });

    testWidgets('a card with no preview keeps the chevron inside the '
        'navigable region', (tester) async {
      // There it is part of the tap target, which is worth more than the
      // ordering it would gain by moving out.
      final observer = _RecordingNavigatorObserver();
      await tester.pumpWidget(
        _wrap(
          AspectCard(
            aspect: _aspect(),
            color: AppColors.phase1,
            foregroundColor: AppColors.phase1OnLight,
          ),
          observer: observer,
        ),
      );

      await tester.tap(find.byIcon(CupertinoIcons.chevron_right));
      await tester.pumpAndSettle();

      expect(observer.pushed, hasLength(2), reason: 'the card navigated');
      expect(find.byType(AspectScreen), findsOneWidget);
    });
  });
}
