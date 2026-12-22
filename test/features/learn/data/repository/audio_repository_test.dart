import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:phonix/features/learn/data/repository/audio_repository.dart';
import 'package:phonix/features/learn/data/service/audio_service.dart';

class MockAudioService extends Mock implements AudioService {}

void main() {
  late MockAudioService service;
  late AudioRepository repository;

  setUp(() {
    service = MockAudioService();
    repository = AudioRepository(service: service);
  });

  group('AudioRepository.play', () {
    test('delegates to service.play with the given assetPath once', () async {
      const assetPath = 'assets/audio/rain.mp3';
      when(() => service.play(assetPath)).thenAnswer((_) async {});

      await repository.play(assetPath);

      verify(() => service.play(assetPath)).called(1);
      verifyNever(() => service.stop());
      verifyNever(() => service.dispose());
    });

    test('propagates exception thrown by service.play', () async {
      const assetPath = 'assets/audio/rain.mp3';
      final error = Exception('play failed');
      when(() => service.play(assetPath)).thenAnswer((_) async => throw error);

      await expectLater(
        repository.play(assetPath),
        throwsA(same(error)),
      );
      verify(() => service.play(assetPath)).called(1);
    });
  });

  group('AudioRepository.stop', () {
    test('delegates to service.stop once', () async {
      when(() => service.stop()).thenAnswer((_) async {});

      await repository.stop();

      verify(() => service.stop()).called(1);
      verifyNever(() => service.play(any()));
      verifyNever(() => service.dispose());
    });

    test('propagates exception thrown by service.stop', () async {
      final error = Exception('stop failed');
      when(() => service.stop()).thenAnswer((_) async => throw error);

      await expectLater(
        repository.stop(),
        throwsA(same(error)),
      );
      verify(() => service.stop()).called(1);
    });
  });

  group('AudioRepository.playbackComplete', () {
    test('surfaces the service stream unchanged', () async {
      final completions = StreamController<void>();
      addTearDown(completions.close);
      when(() => service.playbackComplete)
          .thenAnswer((_) => completions.stream);

      final emitted = <void>[];
      final subscription = repository.playbackComplete.listen(emitted.add);
      addTearDown(subscription.cancel);

      completions
        ..add(null)
        ..add(null);
      await Future<void>.delayed(Duration.zero);

      expect(emitted, hasLength(2));
    });
  });

  group('AudioRepository default service', () {
    testWidgets('builds its own player when none is injected', (tester) async {
      // The default is what lets a ViewModel hold this repository without
      // importing anything from `data/service/`, which `CLAUDE.md` →
      // Dependency rules forbids above the data layer.
      expect(AudioRepository.new, returnsNormally);
      await tester.pump();
    });
  });

  group('AudioRepository.dispose', () {
    test('delegates to service.dispose once', () async {
      when(() => service.dispose()).thenAnswer((_) async {});

      await repository.dispose();

      verify(() => service.dispose()).called(1);
      verifyNever(() => service.play(any()));
      verifyNever(() => service.stop());
    });

    test('propagates exception thrown by service.dispose', () async {
      final error = Exception('dispose failed');
      when(() => service.dispose()).thenAnswer((_) async => throw error);

      await expectLater(
        repository.dispose(),
        throwsA(same(error)),
      );
      verify(() => service.dispose()).called(1);
    });
  });
}
