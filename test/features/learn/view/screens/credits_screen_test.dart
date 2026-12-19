@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phonix/features/learn/data/repository/sound_repository.dart';
import 'package:phonix/features/learn/data/service/sound_attributions.dart';
import 'package:phonix/features/learn/domain/model/attribution.dart';
import 'package:phonix/features/learn/domain/model/sound.dart';
import 'package:phonix/features/learn/domain/model/sound_aspect.dart';
import 'package:phonix/features/learn/view/screens/credits_screen.dart';
import 'package:phonix/features/learn/viewmodel/credits_state.dart';
import 'package:phonix/features/learn/viewmodel/credits_viewmodel.dart';
import 'package:phonix/theme/app_colors.dart';

// ---------------------------------------------------------------------------
// Fakes
// ---------------------------------------------------------------------------

/// A repository the screen's ViewModel never reads, because [load] is a no-op.
class _UnreadSoundRepository implements SoundRepository {
  const _UnreadSoundRepository();

  @override
  Future<Map<String, Sound>> getSounds(SoundAspect aspect) async =>
      throw StateError('the seeded ViewModel must not read a repository');
}

/// A [CreditsViewModel] frozen at one state, so a widget test can render a
/// state without driving a repository to produce it.
class _FakeCreditsViewModel extends CreditsViewModel {
  _FakeCreditsViewModel(CreditsState seed)
    : super(repository: const _UnreadSoundRepository()) {
    emit(seed);
  }

  @override
  Future<void> load() async {}
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Attribution _credit(String name) => Attribution(
  soundName: '$name.wav',
  author: 'author-$name',
  licence: 'Attribution',
  url: 'https://freesound.org/people/author-$name/sounds/1/',
);

Widget _wrap(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: child,
    );

Future<void> _pumpState(
  WidgetTester tester,
  CreditsState state, {
  Brightness brightness = Brightness.light,
}) async {
  await tester.pumpWidget(
    _wrap(
      CreditsScreen(viewModel: _FakeCreditsViewModel(state)),
      brightness: brightness,
    ),
  );
  await tester.pumpAndSettle();
}

BoxDecoration _decorationOf(WidgetTester tester, Finder finder) =>
    tester.widget<Container>(finder).decoration! as BoxDecoration;

void main() {
  group('CreditsScreen', () {
    testWidgets('titles itself so the tab it opens from is obvious', (
      tester,
    ) async {
      await _pumpState(tester, CreditsStateLoaded(credits: [_credit('car')]));

      // SliverAppBar.large paints the title twice: collapsed and expanded.
      expect(find.text('Audio credits'), findsWidgets);
    });

    testWidgets('shows a labelled spinner while loading', (tester) async {
      await tester.pumpWidget(
        _wrap(
          CreditsScreen(
            viewModel: _FakeCreditsViewModel(CreditsStateLoading()),
          ),
        ),
      );
      await tester.pump();

      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(indicator.semanticsLabel, 'Loading credits');
      expect(find.text(CreditsScreen.modificationNote), findsNothing);
    });

    testWidgets('lists every field of every credit', (tester) async {
      final credit = _credit('car');
      await _pumpState(tester, CreditsStateLoaded(credits: [credit]));

      expect(find.text(credit.soundName), findsOneWidget);
      expect(find.text('by ${credit.author}'), findsOneWidget);
      expect(find.text(credit.licence), findsOneWidget);
      expect(find.text(credit.url), findsOneWidget);
    });

    for (final count in const [1, 2, 5]) {
      testWidgets('renders $count row(s) when the data has $count', (
        tester,
      ) async {
        await _pumpState(
          tester,
          CreditsStateLoaded(
            credits: [for (var i = 0; i < count; i++) _credit('sound$i')],
          ),
        );

        expect(
          find.text('Attribution', skipOffstage: false),
          findsNWidgets(count),
          reason: 'the count must come from the data, never from the screen',
        );
      });
    }

    testWidgets('shows the modification note once, not per clip', (
      tester,
    ) async {
      await _pumpState(
        tester,
        CreditsStateLoaded(credits: [_credit('a'), _credit('b')]),
      );

      expect(find.text(CreditsScreen.modificationNote), findsOneWidget);
      expect(
        CreditsScreen.modificationNote,
        contains('changed'),
        reason: 'CC-BY requires the licensee to say the work was modified',
      );
    });

    testWidgets('introduces the list with the licence it discharges', (
      tester,
    ) async {
      await _pumpState(tester, CreditsStateLoaded(credits: [_credit('a')]));

      expect(find.text(CreditsScreen.introduction), findsOneWidget);
      expect(CreditsScreen.introduction, contains('Attribution'));
    });

    testWidgets('shows the URL as selectable text, not a tappable link', (
      tester,
    ) async {
      final credit = _credit('car');
      await _pumpState(tester, CreditsStateLoaded(credits: [credit]));

      expect(
        find.descendant(
          of: find.byType(SelectableText),
          matching: find.text(credit.url),
        ),
        findsOneWidget,
      );
      expect(
        find.byType(InkWell),
        findsNothing,
        reason: 'no launcher dependency, so nothing here is tappable',
      );
    });

    testWidgets('announces each credit as one node', (tester) async {
      final handle = tester.ensureSemantics();
      final credit = _credit('car');
      await _pumpState(tester, CreditsStateLoaded(credits: [credit]));

      expect(
        find.bySemanticsLabel(
          'car.wav, by author-car. Licence: Attribution. '
          'Source: ${credit.url}',
        ),
        findsOneWidget,
      );

      handle.dispose();
    });

    testWidgets('says so when nothing needs crediting', (tester) async {
      await _pumpState(tester, CreditsStateLoaded(credits: const []));

      expect(find.text(CreditsScreen.emptyMessage), findsOneWidget);
      expect(find.text(CreditsScreen.modificationNote), findsNothing);
      expect(find.byType(SelectableText), findsNothing);
    });

    testWidgets('shows the ViewModel-s message on error', (tester) async {
      await _pumpState(tester, CreditsStateError(message: 'It broke.'));

      expect(find.text('It broke.'), findsOneWidget);
      expect(find.byType(SelectableText), findsNothing);
    });

    testWidgets('rebuilds when the ViewModel emits', (tester) async {
      final vm = _FakeCreditsViewModel(CreditsStateLoading());
      await tester.pumpWidget(_wrap(CreditsScreen(viewModel: vm)));
      await tester.pump();

      vm.emit(CreditsStateLoaded(credits: [_credit('car')]));
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('car.wav'), findsOneWidget);
    });
  });

  group('colours', () {
    testWidgets('light mode uses the light AppColors tokens', (tester) async {
      await _pumpState(tester, CreditsStateLoaded(credits: [_credit('car')]));

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, AppColors.surfaceContainerLow);

      final card = _decorationOf(
        tester,
        find.ancestor(
          of: find.text('car.wav'),
          matching: find.byType(Container),
        ),
      );
      expect(card.color, AppColors.surfaceContainerLowest);
      expect((card.border! as Border).top.color, AppColors.outlineVariant);
      expect(
        tester.widget<Text>(find.text('car.wav')).style!.color,
        AppColors.onSurface,
      );
      expect(
        tester.widget<Text>(find.text('Attribution')).style!.color,
        AppColors.onSurfaceVariant,
      );
    });

    testWidgets('dark mode uses the dark AppColors tokens', (tester) async {
      await _pumpState(
        tester,
        CreditsStateLoaded(credits: [_credit('car')]),
        brightness: Brightness.dark,
      );

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, AppColors.surfaceContainerLowDark);

      final card = _decorationOf(
        tester,
        find.ancestor(
          of: find.text('car.wav'),
          matching: find.byType(Container),
        ),
      );
      expect(card.color, AppColors.surfaceContainerLowestDark);
      expect((card.border! as Border).top.color, AppColors.outlineVariantDark);
      expect(
        tester.widget<Text>(find.text('car.wav')).style!.color,
        AppColors.onSurfaceDark,
      );
      expect(
        tester.widget<Text>(find.text('Attribution')).style!.color,
        AppColors.onSurfaceVariantDark,
      );
      expect(
        tester.widget<Text>(find.text(CreditsScreen.introduction)).style!.color,
        AppColors.onSurfaceVariantDark,
      );
    });

    testWidgets('the message states use the variant text colour in both '
        'themes', (tester) async {
      await _pumpState(tester, CreditsStateError(message: 'It broke.'));
      expect(
        tester.widget<Text>(find.text('It broke.')).style!.color,
        AppColors.onSurfaceVariant,
      );

      await _pumpState(
        tester,
        CreditsStateError(message: 'It broke.'),
        brightness: Brightness.dark,
      );
      expect(
        tester.widget<Text>(find.text('It broke.')).style!.color,
        AppColors.onSurfaceVariantDark,
      );
    });
  });

  group('without an injected ViewModel', () {
    testWidgets('builds its own and loads the bundled credits', (tester) async {
      await tester.pumpWidget(_wrap(const CreditsScreen()));
      await tester.pumpAndSettle();

      final first = soundAttributions.values.first;
      expect(find.text(first.soundName), findsOneWidget);
      // Several bundled clips share an uploader, so this is not unique.
      expect(find.text('by ${first.author}'), findsAtLeastNWidgets(1));
      expect(find.text(CreditsScreen.modificationNote), findsOneWidget);
    });
  });

  group('layering', () {
    test('the screen imports no repository or service', () {
      final source = File('lib/features/learn/view/screens/credits_screen.dart')
          .readAsStringSync();

      expect(
        RegExp('''import ['"][^'"]*/data/''').hasMatch(source),
        isFalse,
        reason:
            'CLAUDE.md -> Never: import repositories or services directly in '
            'a View; the ViewModel owns the default',
      );
    });
  });
}
