import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shimmer/shimmer.dart';
import 'package:phonix/core/widgets/semantic_button.dart';
import 'package:phonix/features/learn/data/repository/audio_repository.dart';
import 'package:phonix/features/learn/data/repository/curriculum_repository.dart';
import 'package:phonix/features/learn/data/repository/sound_repository.dart';
import 'package:phonix/features/learn/data/service/audio_service.dart';
import 'package:phonix/features/learn/data/service/local_curriculum_service.dart';
import 'package:phonix/features/learn/data/service/remote_curriculum_service.dart';
import 'package:phonix/features/learn/domain/model/aspect.dart';
import 'package:phonix/features/learn/domain/model/phase.dart';
import 'package:phonix/features/learn/domain/model/sound.dart';
import 'package:phonix/features/learn/domain/model/sound_aspect.dart';
import 'package:phonix/features/learn/view/screens/phase_screen.dart';
import 'package:phonix/features/learn/view/widgets/aspect_card.dart';
import 'package:phonix/features/learn/view/widgets/bullet_list.dart';
import 'package:phonix/features/learn/view/widgets/briefing_card.dart';
import 'package:phonix/features/learn/viewmodel/aspect_state.dart';
import 'package:phonix/features/learn/viewmodel/aspect_viewmodel.dart';
import 'package:phonix/theme/app_colors.dart';

// ---------------------------------------------------------------------------
// Fake repository (no-op; never called — load() is overridden)
// ---------------------------------------------------------------------------

class _FakeCurriculumRepository extends CurriculumRepository {
  _FakeCurriculumRepository()
      : super(
          remote: RemoteCurriculumService(),
          local: LocalCurriculumService(),
        );

  @override
  Future<List<Phase>> getPhases() async => const [];

  @override
  Future<List<Aspect>> getAspects(int phaseNumber) async => const [];
}

// ---------------------------------------------------------------------------
// Fake audio and sound layers (no real player in a widget test)
// ---------------------------------------------------------------------------

/// [play] resolves when the clip starts, as a real player's does; the clip
/// running out is a separate event only [endClip] fires.
class _FakeAudioService implements AudioService {
  final List<String> calls = [];
  final StreamController<void> _completions = StreamController<void>.broadcast();

  /// Whether a clip is sounding right now.
  bool isSounding = false;

  /// Ends the sounding clip the way the audio running out does.
  void endClip() {
    isSounding = false;
    _completions.add(null);
  }

  @override
  Future<void> play(String assetPath) async {
    calls.add('play:$assetPath');
    isSounding = true;
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
    isSounding = false;
  }

  @override
  Future<void> dispose() async {
    calls.add('dispose');
    _completions.close();
  }

  @override
  Stream<void> get playbackComplete => _completions.stream;
}

class _FakeSoundRepository implements SoundRepository {
  @override
  Future<Map<String, Sound>> getSounds(SoundAspect aspect) async => {
        'first': BundledSound(path: 'assets/sounds/${aspect.name}/first.mp3'),
      };
}

// ---------------------------------------------------------------------------
// Fake ViewModel
// ---------------------------------------------------------------------------

class _FakeAspectViewModel extends AspectViewModel {
  _FakeAspectViewModel(AspectState seed, {super.phaseNumber = 1, AudioService? audio})
      : super(
          repository: _FakeCurriculumRepository(),
          soundRepository: _FakeSoundRepository(),
          audioRepository: AudioRepository(service: audio ?? _FakeAudioService()),
        ) {
    emit(seed);
  }

  @override
  Future<void> load() async {}
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

final _testPhase = Phase(
  id: 1,
  title: 'Phase 1',
  description: 'Rhyme and alliteration',
  about: 'Phase 1 develops listening skills.',
  learningGoals: const ['Goal 1'],
  tipsForHome: const ['Tip 1'],
);

Aspect _aspect(int n) => Aspect(
      number: n,
      title: 'Aspect $n',
      description: 'desc',
      activityLabel: 'activity',
      iconKey: 'rhyme',
      parentGuide: 'guide',
    );

/// The preview buttons inside the aspect cards — the screen's other
/// [SemanticButton]s (the briefing and tips headers) are not previews.
Finder _previewButtons() => find.descendant(
      of: find.byType(AspectCard),
      matching: find.byType(SemanticButton),
    );

Widget _wrap(AspectViewModel vm,
        {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: PhaseScreen(phase: _testPhase, viewModel: vm),
    );

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('PhaseScreen', () {
    testWidgets('AspectStateLoading shows shimmer loading widget', (tester) async {
      final vm = _FakeAspectViewModel(AspectStateLoading());
      await tester.pumpWidget(_wrap(vm));

      expect(find.byType(Shimmer), findsWidgets);
    });

    testWidgets('AspectStateLoaded with empty list renders no AspectCards', (tester) async {
      final vm = _FakeAspectViewModel(AspectStateLoaded(aspects: const []));
      await tester.pumpWidget(_wrap(vm));

      expect(find.byType(AspectCard), findsNothing);
      expect(find.byType(Shimmer), findsNothing);
    });

    testWidgets('AspectStateLoaded with non-empty list renders AspectCards', (tester) async {
      final aspects = [_aspect(1), _aspect(2), _aspect(3)];
      final vm = _FakeAspectViewModel(AspectStateLoaded(aspects: aspects));
      await tester.pumpWidget(_wrap(vm));
      await tester.pump();

      expect(find.byType(AspectCard), findsNWidgets(aspects.length));
    });

    testWidgets('AspectStateError renders no AspectCards', (tester) async {
      final vm = _FakeAspectViewModel(
        AspectStateError(message: 'Could not load activities. Please try again.'),
      );
      await tester.pumpWidget(_wrap(vm));

      expect(find.byType(AspectCard), findsNothing);
      expect(find.byType(Shimmer), findsNothing);
    });

    testWidgets('briefing card collapses when header is tapped', (tester) async {
      final vm = _FakeAspectViewModel(AspectStateLoaded(aspects: const []));
      await tester.pumpWidget(_wrap(vm));

      // Briefing content is visible initially (expanded = true).
      expect(find.text(_testPhase.about), findsOneWidget);

      // Tap the About header to collapse.
      await tester.tap(find.text('About ${_testPhase.title}'));
      await tester.pumpAndSettle();

      // Briefing content is now hidden (expanded = false).
      expect(find.text(_testPhase.about), findsNothing);
    });

    testWidgets(
        'Brightness.dark: scaffold uses surfaceContainerLowDark and BriefingCard uses dark phase tokens',
        (tester) async {
      final vm = _FakeAspectViewModel(AspectStateLoaded(aspects: const []));
      await tester.pumpWidget(_wrap(vm, brightness: Brightness.dark));

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, AppColors.surfaceContainerLowDark);

      // BriefingCard outer container background uses phasesDark[0]@8% in dark.
      final outer = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(BriefingCard),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = outer.decoration as BoxDecoration;
      expect(decoration.color,
          AppColors.phasesDark[0].withValues(alpha: 0.08));
    });

    testWidgets(
        'Brightness.dark: loading state uses dark shimmer tokens',
        (tester) async {
      final vm = _FakeAspectViewModel(AspectStateLoading());
      await tester.pumpWidget(_wrap(vm, brightness: Brightness.dark));

      final shimmer = tester.widget<Shimmer>(find.byType(Shimmer).first);
      expect(shimmer.gradient.colors.first, AppColors.surfaceContainerHighDark);
      expect(shimmer.gradient.colors[2], AppColors.surfaceContainerLowDark);
    });

    testWidgets(
        'Brightness.dark: AspectCard receives phasesDark and phasesOnDark tokens for the phase',
        (tester) async {
      final aspects = [_aspect(1)];
      final vm = _FakeAspectViewModel(AspectStateLoaded(aspects: aspects));
      await tester.pumpWidget(_wrap(vm, brightness: Brightness.dark));
      await tester.pump();

      final card = tester.widget<AspectCard>(find.byType(AspectCard));
      expect(card.color, AppColors.phasesDark[0]);
      expect(card.foregroundColor, AppColors.phasesOnDark[0]);
    });

    testWidgets('tips section expands when tapped and shows bullet list', (tester) async {
      final vm = _FakeAspectViewModel(AspectStateLoaded(aspects: const []));
      await tester.pumpWidget(_wrap(vm));

      // Tips content is hidden initially (_expanded = false).
      expect(find.byType(BulletList), findsOneWidget); // learningGoals BulletList
      expect(find.text('Tip 1'), findsNothing);

      // Tap the tips header to expand.
      await tester.tap(find.text('Tips for home'));
      await tester.pumpAndSettle();

      // Tips bullet list is now visible.
      expect(find.text('Tip 1'), findsOneWidget);
    });
  });

  group('PhaseScreen preview playback', () {
    testWidgets('gives a preview button to Aspects 1-6 but not to Aspect 7',
        (tester) async {
      final vm = _FakeAspectViewModel(
        AspectStateLoaded(aspects: [for (int i = 1; i <= 7; i++) _aspect(i)]),
      );
      await tester.pumpWidget(_wrap(vm));
      await tester.pump();

      expect(find.byType(AspectCard), findsNWidgets(7));
      expect(_previewButtons(), findsNWidgets(6));
      final cards = tester.widgetList<AspectCard>(find.byType(AspectCard));
      expect(
        cards.map((card) => card.onPlayPressed != null),
        [true, true, true, true, true, true, false],
      );
    });

    testWidgets('gives no preview button to a phase with no bundled sounds',
        (tester) async {
      final vm = _FakeAspectViewModel(
        AspectStateLoaded(aspects: [_aspect(1), _aspect(2)]),
        phaseNumber: 2,
      );
      await tester.pumpWidget(_wrap(vm));
      await tester.pump();

      expect(find.byType(AspectCard), findsNWidgets(2));
      expect(_previewButtons(), findsNothing);
    });

    testWidgets('tapping a preview button plays that aspect and redraws the '
        'card as playing', (tester) async {
      final audio = _FakeAudioService();
      final vm = _FakeAspectViewModel(
        AspectStateLoaded(aspects: [_aspect(1), _aspect(2)]),
        audio: audio,
      );
      await tester.pumpWidget(_wrap(vm));
      await tester.pump();

      await tester.tap(_previewButtons().at(1));
      await tester.pumpAndSettle();

      expect(audio.calls, ['stop', 'play:assets/sounds/aspect2/first.mp3']);
      final cards = tester.widgetList<AspectCard>(find.byType(AspectCard));
      expect(cards.map((card) => card.isPlaying), [false, true]);
      expect(find.byIcon(CupertinoIcons.stop_fill), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.play_fill), findsOneWidget);
    });

    testWidgets('tapping the playing aspect stops it', (tester) async {
      final audio = _FakeAudioService();
      final vm = _FakeAspectViewModel(
        AspectStateLoaded(aspects: [_aspect(1)]),
        audio: audio,
      );
      await tester.pumpWidget(_wrap(vm));
      await tester.pump();

      await tester.tap(_previewButtons());
      await tester.pumpAndSettle();
      expect(find.byIcon(CupertinoIcons.stop_fill), findsOneWidget);

      await tester.tap(_previewButtons());
      await tester.pumpAndSettle();

      expect(audio.calls.last, 'stop');
      expect(find.byIcon(CupertinoIcons.play_fill), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.stop_fill), findsNothing);
      final card = tester.widget<AspectCard>(find.byType(AspectCard));
      expect(card.isPlaying, isFalse);
    });

    testWidgets(
        'built without an injected ViewModel, it loads the real Phase 1 '
        'aspects and previews all but Aspect 7', (tester) async {
      // The default wiring: the screen builds its own ViewModel, which builds
      // the bundled sound repository and a real player.
      await tester.pumpWidget(MaterialApp(home: PhaseScreen(phase: _testPhase)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(AspectCard), findsNWidgets(7));
      expect(_previewButtons(), findsNWidgets(6));

      // Tear the screen down so the real player is released.
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pump();
    });

    testWidgets('the stop control stays up for as long as the clip sounds',
        (tester) async {
      // The behaviour the definition of done asks for, and the one a fake
      // whose play() stood in for the end of the clip would hide: the
      // control has to offer "stop" while there is still something to stop.
      final audio = _FakeAudioService();
      final vm = _FakeAspectViewModel(
        AspectStateLoaded(aspects: [_aspect(1)]),
        audio: audio,
      );
      await tester.pumpWidget(_wrap(vm));
      await tester.pump();

      await tester.tap(_previewButtons());
      await tester.pumpAndSettle();

      expect(audio.isSounding, isTrue);
      expect(find.byIcon(CupertinoIcons.stop_fill), findsOneWidget);
      expect(
        tester.getSemantics(_previewButtons()).label,
        'Stop preview sound',
      );
    });

    testWidgets('the control returns to play when the clip runs out',
        (tester) async {
      final audio = _FakeAudioService();
      final vm = _FakeAspectViewModel(
        AspectStateLoaded(aspects: [_aspect(1)]),
        audio: audio,
      );
      await tester.pumpWidget(_wrap(vm));
      await tester.pump();
      await tester.tap(_previewButtons());
      await tester.pumpAndSettle();

      audio.endClip();
      await tester.pumpAndSettle();

      expect(find.byIcon(CupertinoIcons.play_fill), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.stop_fill), findsNothing);
      expect(
        tester.getSemantics(_previewButtons()).label,
        'Play preview sound for Aspect 1',
      );
      // A clip that ran out needs no stop call; the player already stopped.
      expect(audio.calls, ['stop', 'play:assets/sounds/aspect1/first.mp3']);
    });

    testWidgets('leaving the screen stops and releases the player',
        (tester) async {
      final audio = _FakeAudioService();
      final vm = _FakeAspectViewModel(
        AspectStateLoaded(aspects: [_aspect(1)]),
        audio: audio,
      );
      await tester.pumpWidget(_wrap(vm));
      await tester.pump();
      await tester.tap(_previewButtons());
      await tester.pumpAndSettle();

      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pump();

      expect(audio.calls.sublist(audio.calls.length - 2), ['stop', 'dispose']);
    });
  });
}
