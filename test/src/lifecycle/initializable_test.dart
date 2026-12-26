// Copyright (C) 2026 Fiber
//
// All rights reserved. This script, including its code and logic, is the
// exclusive property of Fiber. Redistribution, reproduction,
// or modification of any part of this script is strictly prohibited
// without prior written permission from Fiber.
//
// Conditions of use:
// - The code may not be copied, duplicated, or used, in whole or in part,
//   for any purpose without explicit authorization.
// - Redistribution of this code, with or without modification, is not
//   permitted unless expressly agreed upon by Fiber.
// - The name "Fiber" and any associated branding, logos, or
//   trademarks may not be used to endorse or promote derived products
//   or services without prior written approval.
//
// Disclaimer:
// THIS SCRIPT AND ITS CODE ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND,
// EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE, OR NON-INFRINGEMENT. IN NO EVENT SHALL
// Fiber BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
// EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING BUT NOT LIMITED TO LOSS OF USE,
// DATA, PROFITS, OR BUSINESS INTERRUPTION) ARISING OUT OF OR RELATED TO THE USE
// OR INABILITY TO USE THIS SCRIPT, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
//
// Unauthorized copying or reproduction of this script, in whole or in part,
// is a violation of applicable intellectual property laws and will result
// in legal action.

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:fiber_observable/fiber_observable.dart';
import 'package:test/test.dart';

import '../../support/recorder.dart';

void main() {
  test('a member called before initialize throws a NotInitializedError naming the class', () {
    // Arrange
    final store = _Store();

    // Act
    void act() => store.read();

    // Assert
    expect(
      act,
      throwsA(
        isA<NotInitializedError>()
            .having((error) => error.name, 'name', '_Store')
            .having((error) => error.remedy, 'remedy', 'await initialize() first')
            .having(
              (error) => error.toString(),
              'toString',
              'NotInitializedError: _Store is not initialized: await initialize() first.',
            ),
      ),
    );
    expect(store.isInitialized.value, isFalse);
  });

  test('initialize sets the object up and turns isInitialized true', () async {
    // Arrange
    final store = _Store();

    // Act
    await store.initialize('prices');

    // Assert
    expect(store.isInitialized.value, isTrue);
    expect(store.read(), 'prices');
    expect(store.setups, 1);
  });

  test('initialize called again after it completed returns at once and ignores its arguments', () async {
    // Arrange
    final store = _Store();
    await store.initialize('prices');

    // Act
    await store.initialize('rates');

    // Assert
    expect(store.setups, 1);
    expect(store.read(), 'prices');
    expect(store.isInitialized.value, isTrue);
  });

  test('two initialize calls at the same time share one future and one setup', () async {
    // Arrange
    final gate = Completer<void>();
    final store = _Store(gate: gate);

    // Act
    final first = store.initialize('prices');
    final second = store.initialize('rates');
    gate.complete();
    await Future.wait([first, second]);

    // Assert
    expect(identical(first, second), isTrue);
    expect(store.setups, 1);
    expect(store.read(), 'prices');
  });

  test('a setup that throws leaves isInitialized false and a later initialize tries again', () async {
    // Arrange
    final store = _Store(failures: 1);

    // Act
    final failed = store.initialize('prices');
    await expectLater(failed, throwsA(isA<StateError>()));
    final isInitializedAfterFailure = store.isInitialized.value;
    await store.initialize('rates');

    // Assert
    expect(isInitializedAfterFailure, isFalse);
    expect(store.setups, 2);
    expect(store.read(), 'rates');
    expect(store.isInitialized.value, isTrue);
  });

  test('a setup that throws before its first await also allows a later initialize', () async {
    // Arrange
    final store = _Store(failures: 1, isFailingAtOnce: true);

    // Act
    await expectLater(store.initialize('prices'), throwsA(isA<StateError>()));
    await store.initialize('rates');

    // Assert
    expect(store.read(), 'rates');
  });

  test('initialize after dispose sets the object up again', () async {
    // Arrange
    final store = _Store();
    await store.initialize('prices');
    await store.dispose();

    // Act
    await store.initialize('rates');

    // Assert
    expect(store.isInitialized.value, isTrue);
    expect(store.setups, 2);
    expect(store.read(), 'rates');
  });

  test('dispose before initialize does nothing', () async {
    // Arrange
    final store = _Store();

    // Act
    await store.dispose();

    // Assert
    expect(store.teardowns, 0);
    expect(store.isInitialized.value, isFalse);
  });

  test('dispose twice tears down once', () async {
    // Arrange
    final store = _Store();
    await store.initialize('prices');

    // Act
    await store.dispose();
    await store.dispose();

    // Assert
    expect(store.teardowns, 1);
    expect(store.isInitialized.value, isFalse);
    expect(store.read, throwsA(isA<NotInitializedError>()));
  });

  test('two dispose calls at the same time share one teardown', () async {
    // Arrange
    final store = _Store();
    await store.initialize('prices');

    // Act
    await Future.wait([store.dispose(), store.dispose()]);

    // Assert
    expect(store.teardowns, 1);
  });

  test('dispose while initialize runs waits for it to end, then disposes', () async {
    // Arrange
    final gate = Completer<void>();
    final store = _Store(gate: gate);
    final setup = store.initialize('prices');

    // Act
    final disposed = store.dispose();
    await Recorder.flush();
    final teardownsBeforeSetupEnds = store.teardowns;
    gate.complete();
    await Future.wait([setup, disposed]);

    // Assert
    expect(teardownsBeforeSetupEnds, 0);
    expect(store.setups, 1);
    expect(store.teardowns, 1);
    expect(store.isInitialized.value, isFalse);
  });

  test('dispose while a failing initialize runs does nothing once the setup throws', () async {
    // Arrange
    final gate = Completer<void>();
    final store = _Store(gate: gate, failures: 1);
    final setup = store.initialize('prices');

    // Act
    final disposed = store.dispose();
    gate.complete();
    await expectLater(setup, throwsA(isA<StateError>()));
    await disposed;

    // Assert
    expect(store.teardowns, 0);
    expect(store.isInitialized.value, isFalse);
  });

  test('initialize while dispose runs waits for it to end, then sets up', () async {
    // Arrange
    final teardownGate = Completer<void>();
    final store = _Store(teardownGate: teardownGate);
    await store.initialize('prices');
    final disposed = store.dispose();
    await Recorder.flush();

    // Act
    final setup = store.initialize('rates');
    await Recorder.flush();
    final setupsBeforeTeardownEnds = store.setups;
    teardownGate.complete();
    await Future.wait([disposed, setup]);

    // Assert
    expect(setupsBeforeTeardownEnds, 1);
    expect(store.setups, 2);
    expect(store.read(), 'rates');
    expect(store.isInitialized.value, isTrue);
  });

  test('a teardown that throws still turns isInitialized false', () async {
    // Arrange
    final store = _Store(isTeardownFailing: true);
    await store.initialize('prices');

    // Act
    final disposed = store.dispose();

    // Assert
    await expectLater(disposed, throwsA(isA<StateError>()));
    expect(store.isInitialized.value, isFalse);
  });

  test('isInitialized is never closed, so a listener sees every cycle', () async {
    // Arrange
    final store = _Store();
    final recorder = Recorder(store.isInitialized.stream);

    // Act
    await store.initialize('prices');
    await Recorder.flush();
    await store.dispose();
    await Recorder.flush();
    await store.initialize('rates');
    await Recorder.flush();

    // Assert
    expect(recorder.values, [false, true, false, true]);
    expect(recorder.isDone, isFalse);
    await recorder.cancel();
  });

  group('across zones', () {
    const quick = Timeout(Duration(seconds: 5));

    test('dispose outside the fake async zone of the setup completes', () async {
      // Arrange
      final store = _Store();
      fakeAsync((async) {
        unawaited(store.initialize('prices'));
        async.flushMicrotasks();
      });

      // Act
      await store.dispose();

      // Assert
      expect(store.teardowns, 1);
      expect(store.isInitialized.value, isFalse);
    }, timeout: quick);

    test('initialize again outside the fake async zone of the setup returns at once', () async {
      // Arrange
      final store = _Store();
      fakeAsync((async) {
        unawaited(store.initialize('prices'));
        async.flushMicrotasks();
      });

      // Act
      await store.initialize('rates');

      // Assert
      expect(store.setups, 1);
      expect(store.read(), 'prices');
    }, timeout: quick);

    test('initialize after a dispose made in a fake async zone sets up outside it', () async {
      // Arrange
      final store = _Store();
      fakeAsync((async) {
        unawaited(store.initialize('prices'));
        async.flushMicrotasks();
        unawaited(store.dispose());
        async.flushMicrotasks();
      });

      // Act
      await store.initialize('rates');

      // Assert
      expect(store.setups, 2);
      expect(store.read(), 'rates');
      expect(store.isInitialized.value, isTrue);
    }, timeout: quick);

    test('a tear-down disposes what a fake async test body set up', () {
      // Arrange
      final store = _Store();
      addTearDown(() async {
        // Act
        await store.dispose();

        // Assert
        expect(store.teardowns, 1);
        expect(store.isInitialized.value, isFalse);
      });

      fakeAsync((async) {
        unawaited(store.initialize('prices'));
        async.flushMicrotasks();
      });

      expect(store.isInitialized.value, isTrue);
    }, timeout: quick);
  });
}

/// A store set up with a name, whose setup and teardown can be held or made
/// to fail.
final class _Store with Initializable {
  final Completer<void>? gate;
  final Completer<void>? teardownGate;
  final bool isFailingAtOnce;
  final bool isTeardownFailing;
  int failures;
  int setups = 0;
  int teardowns = 0;
  String? _name;

  _Store({
    this.gate,
    this.teardownGate,
    this.failures = 0,
    this.isFailingAtOnce = false,
    this.isTeardownFailing = false,
  });

  Future<void> initialize(String name) => initializing(() => _setUp(name));

  String read() {
    checkInitialized();
    return _name!;
  }

  Future<void> dispose() => disposing(_tearDown);

  Future<void> _setUp(String name) {
    setups++;
    if (isFailingAtOnce && failures > 0) {
      failures--;
      throw StateError('the setup failed');
    }
    return _setUpLater(name);
  }

  Future<void> _setUpLater(String name) async {
    await gate?.future;
    if (failures > 0) {
      failures--;
      throw StateError('the setup failed');
    }
    _name = name;
  }

  Future<void> _tearDown() async {
    teardowns++;
    await teardownGate?.future;
    _name = null;
    if (isTeardownFailing) {
      throw StateError('the teardown failed');
    }
  }
}
