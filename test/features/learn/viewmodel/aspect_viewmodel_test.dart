import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/repository/audio_repository.dart';
import 'package:phonix/features/learn/data/repository/curriculum_repository.dart';
import 'package:phonix/features/learn/data/repository/sound_repository.dart';
import 'package:phonix/features/learn/data/service/audio_service.dart';
import 'package:phonix/features/learn/data/service/local_curriculum_service.dart';
import 'package:phonix/features/learn/data/service/remote_curriculum_service.dart';
import 'package:phonix/features/learn/domain/model/aspect.dart';
import 'package:phonix/features/learn/domain/model/sound.dart';
import 'package:phonix/features/learn/domain/model/sound_aspect.dart';
import 'package:phonix/features/learn/viewmodel/aspect_state.dart';
import 'package:phonix/features/learn/viewmodel/aspect_viewmodel.dart';

// ---------------------------------------------------------------------------
// Fake repository
// ---------------------------------------------------------------------------

class _FakeCurriculumRepository extends CurriculumRepository {
  _FakeCurriculumRepository({
    List<Aspect>? aspects,
    this._throws = false,
  })  : _aspects = aspects ?? const [],
        super(
          remote: RemoteCurriculumService(),
          local: LocalCurriculumService(),
        );

  final List<Aspect> _aspects;
  final bool _throws;

  @override
  Future<List<Aspect>> getAspects(int phaseNumber) async {
    if (_throws) throw Exception('network failure');
    return _aspects;
  }
}

// ---------------------------------------------------------------------------
// Fake audio service — records every call in order
// ---------------------------------------------------------------------------

class _RecordingAudioService implements AudioService {
  _RecordingAudioService({
    this.failPlay = false,
    this.failStop = false,
  });

  final bool failPlay;
  final bool failStop;
  final List<String> calls = [];

  @override
  Future<void> play(String assetPath) async {
    calls.add('play:$assetPath');
    if (failPlay) throw Exception('play failed');
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
    if (failStop) throw Exception('stop failed');
  }

  @override
  Future<void> dispose() async => calls.add('dispose');
}

// ---------------------------------------------------------------------------
// Fake sound repository
// ---------------------------------------------------------------------------

/// Answers with one made-up clip per aspect, so a test never depends on the
/// bundled sound set.
class _FakeSoundRepository implements SoundRepository {
  _FakeSoundRepository({
    this.emptyFor = const <SoundAspect>{},
    this.throws = false,
  });

  /// Aspects to answer with no clips at all for.
  final Set<SoundAspect> emptyFor;
  final bool throws;

  /// Aspects asked for, in order.
  final List<SoundAspect> requested = [];

  /// Holds [getSounds] open for an aspect until the test completes it.
  final Map<SoundAspect, Completer<void>> gates = {};

  static String pathFor(SoundAspect aspect) =>
      'assets/sounds/${aspect.name}/first.mp3';

  @override
  Future<Map<String, Sound>> getSounds(SoundAspect aspect) async {
    requested.add(aspect);
    final gate = gates[aspect];
    if (gate != null) await gate.future;
    if (throws) throw Exception('sound failure');
    if (emptyFor.contains(aspect)) return const {};
    return {
      'first': BundledSound(path: pathFor(aspect)),
      'second': BundledSound(path: 'assets/sounds/${aspect.name}/second.mp3'),
    };
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Aspect _aspect(int number) => Aspect(
      number: number,
      title: 'Aspect $number',
      description: 'desc $number',
      activityLabel: 'activity $number',
      iconKey: 'icon_$number',
      parentGuide: 'guide $number',
    );

AspectViewModel _makeViewModel({
  List<Aspect>? aspects,
  bool throws = false,
  int phaseNumber = 1,
  SoundRepository? soundRepository,
  AudioService? audioService,
}) {
  return AspectViewModel(
    repository: _FakeCurriculumRepository(
      aspects: aspects,
      throws: throws,
    ),
    phaseNumber: phaseNumber,
    soundRepository: soundRepository ?? _FakeSoundRepository(),
    // Always injected: the default would build a real player, which a unit
    // test has no platform for.
    audioRepository: AudioRepository(
      service: audioService ?? _RecordingAudioService(),
    ),
  );
}

/// A loaded ViewModel with [count] aspects, ready for a play/stop test.
Future<AspectViewModel> _loadedViewModel({
  int count = 7,
  int phaseNumber = 1,
  SoundRepository? soundRepository,
  AudioService? audioService,
}) async {
  final vm = _makeViewModel(
    aspects: [for (int i = 1; i <= count; i++) _aspect(i)],
    phaseNumber: phaseNumber,
    soundRepository: soundRepository,
    audioService: audioService,
  );
  await vm.load();
  return vm;
}

int? _playing(AspectViewModel vm) =>
    (vm.state as AspectStateLoaded).playingAspectNumber;

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('AspectViewModel', () {
    test('initial state is AspectStateLoading before load() is called', () {
      final vm = _makeViewModel();
      expect(vm.state, isA<AspectStateLoading>());
      vm.dispose();
    });

    test('load() — success: emits Loading then Loaded with correct aspects', () async {
      final aspects = [_aspect(1), _aspect(2), _aspect(3)];
      final vm = _makeViewModel(aspects: aspects);

      final states = <AspectState>[];
      vm.addListener(() => states.add(vm.state));

      await vm.load();

      expect(states.length, 2);
      expect(states[0], isA<AspectStateLoading>());
      final loaded = states[1] as AspectStateLoaded;
      expect(loaded.aspects, aspects);
      expect(vm.state, isA<AspectStateLoaded>());
      vm.dispose();
    });

    test('load() — repository throws: emits Loading then Error with correct message', () async {
      final vm = _makeViewModel(throws: true);

      final states = <AspectState>[];
      vm.addListener(() => states.add(vm.state));

      await vm.load();

      expect(states.length, 2);
      expect(states[0], isA<AspectStateLoading>());
      final error = states[1] as AspectStateError;
      expect(error.message, 'Could not load activities. Please try again.');
      expect(vm.state, isA<AspectStateError>());
      vm.dispose();
    });

    test('state getter reflects last emitted state after load()', () async {
      final vm = _makeViewModel(aspects: [_aspect(1)]);
      expect(vm.state, isA<AspectStateLoading>());

      await vm.load();

      expect(vm.state, isA<AspectStateLoaded>());
      vm.dispose();
    });

    test('second load() call re-emits AspectStateLoading before next outcome', () async {
      final vm = _makeViewModel(aspects: [_aspect(1)]);

      await vm.load();
      expect(vm.state, isA<AspectStateLoaded>());

      final states = <AspectState>[];
      vm.addListener(() => states.add(vm.state));

      await vm.load();

      expect(states.first, isA<AspectStateLoading>());
      expect(states.last, isA<AspectStateLoaded>());
      vm.dispose();
    });

    test('listener is notified exactly twice per successful load() call', () async {
      final vm = _makeViewModel(aspects: [_aspect(1)]);
      int count = 0;
      vm.addListener(() => count++);

      await vm.load();

      expect(count, 2);
      vm.dispose();
    });

    test('listener is notified exactly twice per failed load() call', () async {
      final vm = _makeViewModel(throws: true);
      int count = 0;
      vm.addListener(() => count++);

      await vm.load();

      expect(count, 2);
      vm.dispose();
    });

    test('a freshly loaded state has nothing playing', () async {
      final vm = await _loadedViewModel();

      expect(_playing(vm), isNull);
      vm.dispose();
    });
  });

  group('AspectViewModel.canPlay', () {
    test('is true for every Phase 1 aspect that has a bundled sound set',
        () async {
      final vm = _makeViewModel();

      for (int number = 1; number <= 6; number++) {
        expect(vm.canPlay(_aspect(number)), isTrue, reason: 'aspect $number');
      }
      vm.dispose();
    });

    test('is false for Aspect 7, which has no bundled sounds', () {
      final vm = _makeViewModel();

      expect(vm.canPlay(_aspect(7)), isFalse);
      vm.dispose();
    });

    test('is false for every aspect of a phase other than Phase 1', () {
      final vm = _makeViewModel(phaseNumber: 2);

      for (int number = 1; number <= 7; number++) {
        expect(vm.canPlay(_aspect(number)), isFalse, reason: 'aspect $number');
      }
      vm.dispose();
    });
  });

  group('AspectViewModel.play', () {
    test('plays the first clip of the aspect and emits its number', () async {
      final audio = _RecordingAudioService();
      final vm = await _loadedViewModel(audioService: audio);
      int notifications = 0;
      vm.addListener(() => notifications++);

      await vm.play(_aspect(1));

      expect(
        audio.calls,
        ['stop', 'play:${_FakeSoundRepository.pathFor(SoundAspect.aspect1)}'],
      );
      expect(_playing(vm), 1);
      expect(notifications, 1);
      vm.dispose();
    });

    test('asks for the sound set that matches each of Aspects 1-6', () async {
      final sounds = _FakeSoundRepository();
      final audio = _RecordingAudioService();
      final vm = await _loadedViewModel(
        soundRepository: sounds,
        audioService: audio,
      );

      for (int number = 1; number <= 6; number++) {
        await vm.play(_aspect(number));
        expect(_playing(vm), number);
      }

      expect(sounds.requested, SoundAspect.values);
      expect(
        audio.calls.where((call) => call.startsWith('play:')),
        [
          for (final aspect in SoundAspect.values)
            'play:${_FakeSoundRepository.pathFor(aspect)}',
        ],
      );
      vm.dispose();
    });

    test('does nothing for an aspect with no bundled sound set', () async {
      final sounds = _FakeSoundRepository();
      final audio = _RecordingAudioService();
      final vm = await _loadedViewModel(
        soundRepository: sounds,
        audioService: audio,
      );
      int notifications = 0;
      vm.addListener(() => notifications++);

      await vm.play(_aspect(7));

      expect(sounds.requested, isEmpty);
      expect(audio.calls, isEmpty);
      expect(_playing(vm), isNull);
      expect(notifications, 0);
      vm.dispose();
    });

    test('does nothing for an aspect of a phase other than Phase 1', () async {
      final sounds = _FakeSoundRepository();
      final audio = _RecordingAudioService();
      final vm = await _loadedViewModel(
        phaseNumber: 2,
        soundRepository: sounds,
        audioService: audio,
      );

      await vm.play(_aspect(1));

      expect(sounds.requested, isEmpty);
      expect(audio.calls, isEmpty);
      expect(_playing(vm), isNull);
      vm.dispose();
    });

    test('stops the playing aspect before starting a different one', () async {
      final audio = _RecordingAudioService();
      final vm = await _loadedViewModel(audioService: audio);

      await vm.play(_aspect(1));
      await vm.play(_aspect(2));

      expect(audio.calls, [
        'stop',
        'play:${_FakeSoundRepository.pathFor(SoundAspect.aspect1)}',
        'stop',
        'play:${_FakeSoundRepository.pathFor(SoundAspect.aspect2)}',
      ]);
      expect(_playing(vm), 2);
      vm.dispose();
    });

    test('a superseded play neither starts its clip nor emits its number',
        () async {
      final sounds = _FakeSoundRepository();
      sounds.gates[SoundAspect.aspect1] = Completer<void>();
      final audio = _RecordingAudioService();
      final vm = await _loadedViewModel(
        soundRepository: sounds,
        audioService: audio,
      );

      final slow = vm.play(_aspect(1));
      await vm.play(_aspect(2));
      sounds.gates[SoundAspect.aspect1]!.complete();
      await slow;

      expect(audio.calls, [
        'stop',
        'stop',
        'play:${_FakeSoundRepository.pathFor(SoundAspect.aspect2)}',
      ]);
      expect(_playing(vm), 2);
      vm.dispose();
    });

    test('an empty sound set plays nothing and leaves nothing playing',
        () async {
      final audio = _RecordingAudioService();
      final vm = await _loadedViewModel(
        soundRepository: _FakeSoundRepository(
          emptyFor: const {SoundAspect.aspect1},
        ),
        audioService: audio,
      );
      int notifications = 0;
      vm.addListener(() => notifications++);

      await vm.play(_aspect(1));

      expect(audio.calls, ['stop']);
      expect(_playing(vm), isNull);
      expect(notifications, 0);
      vm.dispose();
    });

    test('an empty sound set clears an aspect that was already playing',
        () async {
      final audio = _RecordingAudioService();
      final vm = await _loadedViewModel(
        soundRepository: _FakeSoundRepository(
          emptyFor: const {SoundAspect.aspect2},
        ),
        audioService: audio,
      );
      await vm.play(_aspect(1));
      expect(_playing(vm), 1);

      // Aspect 2 answers with no clips, so the previous one is left stopped
      // rather than still showing as playing.
      await vm.play(_aspect(2));

      expect(audio.calls.last, 'stop');
      expect(_playing(vm), isNull);
      vm.dispose();
    });

    test('a failing sound repository leaves nothing playing', () async {
      final vm = await _loadedViewModel(
        soundRepository: _FakeSoundRepository(throws: true),
      );

      await vm.play(_aspect(1));

      expect(_playing(vm), isNull);
      vm.dispose();
    });

    test('a failing player leaves nothing playing', () async {
      final audio = _RecordingAudioService(failPlay: true);
      final vm = await _loadedViewModel(audioService: audio);

      await vm.play(_aspect(1));

      expect(
        audio.calls,
        ['stop', 'play:${_FakeSoundRepository.pathFor(SoundAspect.aspect1)}'],
      );
      expect(_playing(vm), isNull);
      vm.dispose();
    });

    test('a player that cannot stop the previous clip starts no new one',
        () async {
      final audio = _RecordingAudioService(failStop: true);
      final vm = await _loadedViewModel(audioService: audio);

      await vm.play(_aspect(1));

      expect(audio.calls, ['stop']);
      expect(_playing(vm), isNull);
      vm.dispose();
    });

    test('plays the clip but emits nothing while the list is still loading',
        () async {
      final audio = _RecordingAudioService();
      final vm = _makeViewModel(audioService: audio);
      int notifications = 0;
      vm.addListener(() => notifications++);

      await vm.play(_aspect(1));

      expect(
        audio.calls,
        ['stop', 'play:${_FakeSoundRepository.pathFor(SoundAspect.aspect1)}'],
      );
      expect(vm.state, isA<AspectStateLoading>());
      expect(notifications, 0);
      vm.dispose();
    });
  });

  group('AspectViewModel.stop', () {
    test('stops the player and clears the playing aspect', () async {
      final audio = _RecordingAudioService();
      final vm = await _loadedViewModel(audioService: audio);
      await vm.play(_aspect(3));
      expect(_playing(vm), 3);

      int notifications = 0;
      vm.addListener(() => notifications++);
      await vm.stop();

      expect(audio.calls.last, 'stop');
      expect(_playing(vm), isNull);
      expect(notifications, 1);
      vm.dispose();
    });

    test('clears the playing aspect even when the player fails to stop',
        () async {
      final vm = await _loadedViewModel(
        audioService: _RecordingAudioService(failStop: true),
      );

      await vm.stop();

      expect(_playing(vm), isNull);
      vm.dispose();
    });

    test('emits nothing when there was nothing playing', () async {
      final vm = await _loadedViewModel();
      int notifications = 0;
      vm.addListener(() => notifications++);

      await vm.stop();

      expect(notifications, 0);
      vm.dispose();
    });

    test('a play still in flight cannot start after stop()', () async {
      final sounds = _FakeSoundRepository();
      sounds.gates[SoundAspect.aspect1] = Completer<void>();
      final audio = _RecordingAudioService();
      final vm = await _loadedViewModel(
        soundRepository: sounds,
        audioService: audio,
      );

      final slow = vm.play(_aspect(1));
      await vm.stop();
      sounds.gates[SoundAspect.aspect1]!.complete();
      await slow;

      expect(audio.calls, ['stop', 'stop']);
      expect(_playing(vm), isNull);
      vm.dispose();
    });
  });

  group('AspectViewModel.dispose', () {
    test('stops and disposes the audio repository', () async {
      final audio = _RecordingAudioService();
      final vm = await _loadedViewModel(audioService: audio);
      await vm.play(_aspect(1));

      vm.dispose();
      await Future<void>.delayed(Duration.zero);

      expect(audio.calls.sublist(audio.calls.length - 2), ['stop', 'dispose']);
    });

    test('a play still in flight does not emit after dispose()', () async {
      final sounds = _FakeSoundRepository();
      sounds.gates[SoundAspect.aspect1] = Completer<void>();
      final audio = _RecordingAudioService();
      final vm = await _loadedViewModel(
        soundRepository: sounds,
        audioService: audio,
      );

      final slow = vm.play(_aspect(1));
      vm.dispose();
      sounds.gates[SoundAspect.aspect1]!.complete();

      // Emitting here would throw, because a disposed ChangeNotifier cannot
      // notify.
      await expectLater(slow, completes);
      expect(audio.calls, isNot(contains(startsWith('play:'))));
    });
  });
}
