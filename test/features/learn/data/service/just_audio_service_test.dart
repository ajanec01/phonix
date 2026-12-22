import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:phonix/features/learn/data/service/audio_service.dart';
import 'package:phonix/features/learn/data/service/just_audio_service.dart';

class MockAudioPlayer extends Mock implements AudioPlayer {}

void main() {
  late MockAudioPlayer player;
  late JustAudioService service;

  setUp(() {
    player = MockAudioPlayer();
    service = JustAudioService(player: player);
  });

  test('JustAudioService implements AudioService', () {
    expect(service, isA<AudioService>());
  });

  group('play', () {
    test('calls setAsset then play on the player in order', () async {
      when(() => player.setAsset(any())).thenAnswer((_) async => null);
      when(() => player.play()).thenAnswer((_) async {});

      await service.play('assets/audio/rain.mp3');

      verifyInOrder([
        () => player.setAsset('assets/audio/rain.mp3'),
        () => player.play(),
      ]);
    });
  });

  group('play — resolves at the start of the clip, not its end', () {
    // The guard on the defect this contract exists to prevent.
    // `AudioPlayer.play()`'s future completes only when playback "completes
    // or is paused or stopped". A service that awaited it would resolve at
    // the end of the clip, and every caller showing a stop control while
    // audio is audible would show it only once the audio had stopped.
    test('resolves while player.play() is still outstanding', () async {
      final stillPlaying = Completer<void>();
      addTearDown(() {
        if (!stillPlaying.isCompleted) stillPlaying.complete();
      });
      when(() => player.setAsset(any())).thenAnswer((_) async => null);
      when(() => player.play()).thenAnswer((_) => stillPlaying.future);

      await service.play('assets/audio/rain.mp3').timeout(
            const Duration(seconds: 1),
            onTimeout: () => fail('play() awaited the end of the clip'),
          );

      expect(stillPlaying.isCompleted, isFalse,
          reason: 'the clip is still sounding when play() resolves');
      verify(() => player.play()).called(1);
    });

    test('propagates a setAsset failure, which happens before playback', () {
      final error = Exception('asset missing');
      when(() => player.setAsset(any())).thenAnswer((_) async => throw error);

      expect(service.play('assets/audio/missing.mp3'), throwsA(same(error)));
      verifyNever(() => player.play());
    });

    test('swallows a failure raised after playback has started', () async {
      // The future is dropped, so an error on it would otherwise surface as
      // an unhandled asynchronous error with no caller left to catch it.
      when(() => player.setAsset(any())).thenAnswer((_) async => null);
      when(() => player.play())
          .thenAnswer((_) async => throw Exception('device lost'));

      await expectLater(service.play('assets/audio/rain.mp3'), completes);
      await Future<void>.delayed(Duration.zero);
    });
  });

  group('playbackComplete', () {
    test('emits only when the player reaches the end of the audio', () async {
      final states = StreamController<ProcessingState>();
      addTearDown(states.close);
      when(() => player.processingStateStream).thenAnswer((_) => states.stream);

      final emitted = <void>[];
      final subscription = service.playbackComplete.listen(emitted.add);
      addTearDown(subscription.cancel);

      states
        ..add(ProcessingState.loading)
        ..add(ProcessingState.ready)
        ..add(ProcessingState.completed);
      await Future<void>.delayed(Duration.zero);

      expect(emitted, hasLength(1));

      // `stop()` lands the player on idle, so an explicit stop stays silent.
      states
        ..add(ProcessingState.idle)
        ..add(ProcessingState.buffering);
      await Future<void>.delayed(Duration.zero);

      expect(emitted, hasLength(1));
    });
  });

  group('stop', () {
    test('calls stop on the player', () async {
      when(() => player.stop()).thenAnswer((_) async {});

      await service.stop();

      verify(() => player.stop()).called(1);
    });
  });

  group('dispose', () {
    test('calls dispose on the player', () async {
      when(() => player.dispose()).thenAnswer((_) async {});

      await service.dispose();

      verify(() => player.dispose()).called(1);
    });
  });
}
