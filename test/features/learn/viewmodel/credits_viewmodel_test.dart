@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/repository/sound_repository.dart';
import 'package:phonix/features/learn/data/service/sound_attributions.dart';
import 'package:phonix/features/learn/domain/model/attribution.dart';
import 'package:phonix/features/learn/domain/model/sound.dart';
import 'package:phonix/features/learn/domain/model/sound_aspect.dart';
import 'package:phonix/features/learn/viewmodel/credits_state.dart';
import 'package:phonix/features/learn/viewmodel/credits_viewmodel.dart';

// ---------------------------------------------------------------------------
// Fake repository
// ---------------------------------------------------------------------------

/// A [SoundRepository] with a hand-written data set.
///
/// The ViewModel depends on the abstract contract precisely so this exists:
/// a fake can express "an aspect with nothing in it" and "a clip with no
/// credit", which the real 24-credit bundle cannot be bent into. It also
/// records which aspects were asked for, so "every aspect is swept" is
/// asserted rather than assumed.
class _FakeSoundRepository implements SoundRepository {
  _FakeSoundRepository({this.soundsByAspect = const {}, this.throwOn});

  final Map<SoundAspect, Map<String, Sound>> soundsByAspect;

  /// The aspect whose read fails, or `null` for a source that always answers.
  ///
  /// Mutable so one instance can fail a read and then answer the next one,
  /// which is what a retry after an error looks like.
  SoundAspect? throwOn;

  final List<SoundAspect> requests = [];

  @override
  Future<Map<String, Sound>> getSounds(SoundAspect aspect) async {
    requests.add(aspect);
    if (aspect == throwOn) throw Exception('source failure');
    return soundsByAspect[aspect] ?? const {};
  }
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

BundledSound _sound(String key, {Attribution? attribution}) =>
    BundledSound(path: 'assets/sounds/$key.mp3', attribution: attribution);

/// Records every state the ViewModel emits, in order.
List<CreditsState> _recordStates(CreditsViewModel vm) {
  final states = <CreditsState>[];
  vm.addListener(() => states.add(vm.state));
  return states;
}

void main() {
  group('CreditsViewModel', () {
    test('starts loading, before load() is called', () {
      final vm = CreditsViewModel(repository: _FakeSoundRepository());

      expect(vm.state, isA<CreditsStateLoading>());

      vm.dispose();
    });

    test('emits loading then loaded', () async {
      final vm = CreditsViewModel(
        repository: _FakeSoundRepository(
          soundsByAspect: {
            SoundAspect.aspect4: {
              'car': _sound('car', attribution: _credit('car')),
            },
          },
        ),
      );
      final states = _recordStates(vm);

      await vm.load();

      expect(states, hasLength(2));
      expect(states[0], isA<CreditsStateLoading>());
      expect(states[1], isA<CreditsStateLoaded>());
      expect(vm.state, same(states[1]));

      vm.dispose();
    });

    test('sweeps every aspect, not just one', () async {
      final repository = _FakeSoundRepository();
      final vm = CreditsViewModel(repository: repository);

      await vm.load();

      expect(
        repository.requests,
        SoundAspect.values,
        reason:
            'CLAUDE.md -> Audio licensing obliges the app to credit every '
            'CC-BY clip it ships; a sweep that skipped an aspect would '
            'silently drop that aspect-s credits',
      );

      vm.dispose();
    });

    test('keeps only the clips that carry a credit', () async {
      final credited = _credit('car');
      final vm = CreditsViewModel(
        repository: _FakeSoundRepository(
          soundsByAspect: {
            SoundAspect.aspect1: {'rain': _sound('rain')},
            SoundAspect.aspect4: {
              'car': _sound('car', attribution: credited),
              'uncredited': _sound('uncredited'),
            },
          },
        ),
      );

      await vm.load();

      final state = vm.state as CreditsStateLoaded;
      expect(state.credits, [same(credited)]);

      vm.dispose();
    });

    test('orders credits by aspect, then by the repository order', () async {
      final first = _credit('first');
      final second = _credit('second');
      final third = _credit('third');
      final vm = CreditsViewModel(
        repository: _FakeSoundRepository(
          soundsByAspect: {
            SoundAspect.aspect5: {'third': _sound('third', attribution: third)},
            SoundAspect.aspect4: {
              'first': _sound('first', attribution: first),
              'second': _sound('second', attribution: second),
            },
          },
        ),
      );

      await vm.load();

      expect(
        (vm.state as CreditsStateLoaded).credits,
        [same(first), same(second), same(third)],
        reason:
            'aspect4 is declared after aspect5 in the fake, so an order that '
            'followed the data rather than SoundAspect.values would differ '
            'between launches',
      );

      vm.dispose();
    });

    test('a source that credits nothing loads empty, not an error', () async {
      final vm = CreditsViewModel(
        repository: _FakeSoundRepository(
          soundsByAspect: {
            SoundAspect.aspect1: {'rain': _sound('rain')},
          },
        ),
      );

      await vm.load();

      expect(vm.state, isA<CreditsStateLoaded>());
      expect((vm.state as CreditsStateLoaded).credits, isEmpty);

      vm.dispose();
    });

    test('an empty source loads empty', () async {
      final vm = CreditsViewModel(repository: _FakeSoundRepository());

      await vm.load();

      expect((vm.state as CreditsStateLoaded).credits, isEmpty);

      vm.dispose();
    });

    test('emits an error when a read throws', () async {
      final vm = CreditsViewModel(
        repository: _FakeSoundRepository(throwOn: SoundAspect.aspect1),
      );
      final states = _recordStates(vm);

      await vm.load();

      expect(states.map((s) => s.runtimeType), [
        CreditsStateLoading,
        CreditsStateError,
      ]);
      expect(
        (vm.state as CreditsStateError).message,
        'Could not load credits. Please try again.',
      );

      vm.dispose();
    });

    test('a failure part-way through the sweep is an error, not a partial '
        'list', () async {
      final vm = CreditsViewModel(
        repository: _FakeSoundRepository(
          throwOn: SoundAspect.aspect5,
          soundsByAspect: {
            SoundAspect.aspect4: {
              'car': _sound('car', attribution: _credit('car')),
            },
          },
        ),
      );

      await vm.load();

      expect(
        vm.state,
        isA<CreditsStateError>(),
        reason:
            'half the credits would under-credit the clips the sweep never '
            'reached',
      );

      vm.dispose();
    });

    test('reloading after an error goes back through loading', () async {
      final repository = _FakeSoundRepository(throwOn: SoundAspect.aspect1);
      final vm = CreditsViewModel(repository: repository);
      final states = _recordStates(vm);
      await vm.load();

      repository.throwOn = null;
      await vm.load();

      expect(states.map((s) => s.runtimeType), [
        CreditsStateLoading,
        CreditsStateError,
        CreditsStateLoading,
        CreditsStateLoaded,
      ]);

      vm.dispose();
    });
  });

  group('the default repository', () {
    test('reads the real bundle, crediting every attributed clip', () async {
      final vm = CreditsViewModel();

      await vm.load();

      final credits = (vm.state as CreditsStateLoaded).credits;
      expect(
        credits.toSet(),
        soundAttributions.values.toSet(),
        reason: 'every CC-BY clip the app ships must reach the screen',
      );
      expect(credits, hasLength(soundAttributions.length));

      vm.dispose();
    });
  });

  group('layering', () {
    test('the ViewModel imports no Flutter widget library', () {
      final source = File('lib/features/learn/viewmodel/credits_viewmodel.dart')
          .readAsStringSync();

      for (final forbidden in const [
        'package:flutter/material.dart',
        'package:flutter/widgets.dart',
        'package:flutter/cupertino.dart',
        'package:material_ui/',
        'package:cupertino_ui/',
      ]) {
        expect(
          source,
          isNot(contains(forbidden)),
          reason: 'CLAUDE.md -> Never: import Flutter widgets in a ViewModel',
        );
      }
    });

    test('the ViewModel field is typed as the abstract contract', () {
      final source = File('lib/features/learn/viewmodel/credits_viewmodel.dart')
          .readAsStringSync();

      expect(
        source,
        contains('final SoundRepository _repository;'),
        reason:
            'typing the field as BundledSoundRepository would force every '
            'test to assert against all 24 bundled credits',
      );
    });
  });
}
