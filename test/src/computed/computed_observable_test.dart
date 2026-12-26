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

import 'package:fiber_observable/fiber_observable.dart';
import 'package:test/test.dart';

import '../../support/recorder.dart';

void main() {
  group('value', () {
    test('reads the source each time it is asked for', () {
      // Arrange
      final store = _CountStore();
      final count = store.observe();

      // Act
      store.count = 4;

      // Assert
      expect(count.value, 4);
      expect(store.reads, 1);
    });

    test('throws what the read throws', () {
      // Arrange
      final store = _CountStore()..failure = const _ReadFailure();
      final count = store.observe();

      // Act
      int read() => count.value;

      // Assert
      expect(read, throwsA(isA<_ReadFailure>()));
    });
  });

  group('stream', () {
    test('emits the value read when it is listened to', () async {
      // Arrange
      final store = _CountStore()..count = 2;
      final count = store.observe();

      // Act
      final recorder = Recorder(count.stream);
      await Recorder.flush();

      // Assert
      expect(recorder.values, [2]);
      await recorder.cancel();
    });

    test('emits the value read again after a change', () async {
      // Arrange
      final store = _CountStore();
      final recorder = Recorder(store.observe().stream);
      await Recorder.flush();

      // Act
      store.write(1);
      await Recorder.flush();

      // Assert
      expect(recorder.values, [0, 1]);
      await recorder.cancel();
    });

    test('reads nothing while paused, then once when it resumes', () async {
      // Arrange
      final store = _CountStore();
      final values = <int>[];
      final subscription = store.observe().stream.listen(values.add);
      await Recorder.flush();
      subscription.pause();
      final readsBefore = store.reads;

      // Act
      for (var count = 1; count <= 10; count++) {
        store.write(count);
        await Recorder.flush();
      }
      final readsWhilePaused = store.reads - readsBefore;
      subscription.resume();
      await Recorder.flush();
      await subscription.cancel();

      // Assert
      expect(readsWhilePaused, 0);
      expect(store.reads - readsBefore, 1);
      expect(values, [0, 10]);
    });

    test('reads nothing on resume when no change came while paused', () async {
      // Arrange
      final store = _CountStore();
      final values = <int>[];
      final subscription = store.observe().stream.listen(values.add);
      await Recorder.flush();
      final readsBefore = store.reads;

      // Act
      subscription.pause();
      await Recorder.flush();
      subscription.resume();
      await Recorder.flush();
      await subscription.cancel();

      // Assert
      expect(store.reads, readsBefore);
      expect(values, [0]);
    });

    test('reads once for the changes of one turn of the event loop', () async {
      // Arrange
      final store = _CountStore();
      final recorder = Recorder(store.observe().stream);
      await Recorder.flush();
      final readsBefore = store.reads;

      // Act
      for (var count = 1; count <= 100; count++) {
        store.write(count);
      }
      await Recorder.flush();

      // Assert
      expect(store.reads - readsBefore, 1);
      expect(recorder.values, [0, 100]);
      await recorder.cancel();
    });

    test('emits nothing when the value read again is the same', () async {
      // Arrange
      final store = _CountStore();
      final recorder = Recorder(store.observe().stream);
      await Recorder.flush();

      // Act
      store.write(0);
      await Recorder.flush();

      // Assert
      expect(recorder.values, [0]);
      await recorder.cancel();
    });

    test('emits NaN read again once, on every platform', () async {
      // Arrange
      final writes = StreamController<void>.broadcast(sync: true);
      addTearDown(writes.close);
      final ratio = ComputedObservable<double>(read: () => double.nan, changes: () => writes.stream);
      final recorder = Recorder(ratio.stream);
      await Recorder.flush();

      // Act
      writes.add(null);
      await Recorder.flush();

      // Assert
      expect(recorder.values, hasLength(1));
      await recorder.cancel();
    });

    test('compares the values with the equality it is given', () async {
      // Arrange
      final store = _CountStore();
      final parity = store.observe(same: (previous, next) => previous.isEven == next.isEven);
      final recorder = Recorder(parity.stream);
      await Recorder.flush();

      // Act
      store.write(2);
      await Recorder.flush();
      store.write(3);
      await Recorder.flush();

      // Assert
      expect(recorder.values, [0, 3]);
      await recorder.cancel();
    });

    test('emits a failed read as an error and goes on', () async {
      // Arrange
      final store = _CountStore();
      final events = _EventLog(store.observe().stream);
      await Recorder.flush();

      // Act
      store.failure = const _ReadFailure();
      store.write(1);
      await Recorder.flush();
      store.failure = null;
      store.write(0);
      await Recorder.flush();

      // Assert
      expect(events.entries, ['value 0', 'error _ReadFailure', 'value 0']);
      await events.cancel();
    });

    test('emits a failed first read as an error', () async {
      // Arrange
      final store = _CountStore()..failure = const _ReadFailure();

      // Act
      final events = _EventLog(store.observe().stream);
      await Recorder.flush();

      // Assert
      expect(events.entries, ['error _ReadFailure']);
      await events.cancel();
    });

    test('ends when the changes end', () async {
      // Arrange
      final store = _CountStore();
      final recorder = Recorder(store.observe().stream);
      await Recorder.flush();

      // Act
      await store.close();
      await Recorder.flush();

      // Assert
      expect(recorder.isDone, isTrue);
    });

    test('drops a pending read when the changes end', () async {
      // Arrange
      final store = _CountStore();
      final recorder = Recorder(store.observe().stream);
      await Recorder.flush();
      final readsBefore = store.reads;

      // Act
      store.write(5);
      unawaited(store.close());
      await Recorder.flush();

      // Assert
      expect(store.reads, readsBefore);
      expect(recorder.values, [0]);
      expect(recorder.isDone, isTrue);
    });

    test('stops listening to the changes once cancelled', () async {
      // Arrange
      final store = _CountStore();
      final recorder = Recorder(store.observe().stream);
      await Recorder.flush();

      // Act
      await recorder.cancel();

      // Assert
      expect(store.isListened, isFalse);
    });

    test('lets each listener follow the value on its own', () async {
      // Arrange
      final store = _CountStore();
      final count = store.observe();
      final first = Recorder(count.stream);
      await Recorder.flush();
      store.write(1);
      await Recorder.flush();

      // Act
      final second = Recorder(count.stream);
      store.write(2);
      await Recorder.flush();

      // Assert
      expect(first.values, [0, 1, 2]);
      expect(second.values, [1, 2]);
      await first.cancel();
      await second.cancel();
    });

    test('can be derived like any observable', () async {
      // Arrange
      final store = _CountStore();
      final isEmpty = store.observe().map((count) => count == 0);
      final recorder = Recorder(isEmpty.stream);
      await Recorder.flush();

      // Act
      store.write(3);
      await Recorder.flush();

      // Assert
      expect(isEmpty.value, isFalse);
      expect(recorder.values, [true, false]);
      await recorder.cancel();
      await isEmpty.close();
    });
  });
}

/// A count stored outside of memory, which tells of each write as it
/// happens, as the feed of a database does.
final class _CountStore {
  final StreamController<void> _writes = StreamController<void>.broadcast(sync: true);

  /// The count stored now.
  int count = 0;

  /// What a read throws instead of the count, when not `null`.
  _ReadFailure? failure;

  /// How many times the count was read.
  int reads = 0;

  /// Whether something listens to the writes.
  bool get isListened => _writes.hasListener;

  /// Stores [next] and tells of the write.
  void write(int next) {
    count = next;
    _writes.add(null);
  }

  /// Ends the writes, as a disposed service does.
  Future<void> close() => _writes.close();

  /// The count as an observable, compared with [same] when given.
  ComputedObservable<int> observe({ObservableEquality<int>? same}) =>
      ComputedObservable<int>(read: _read, changes: () => _writes.stream, same: same);

  int _read() {
    reads++;
    final failure = this.failure;
    if (failure != null) {
      throw failure;
    }
    return count;
  }
}

/// The failure of a read of a [_CountStore].
final class _ReadFailure implements Exception {
  const _ReadFailure();
}

/// The values and the errors a stream emits, in order.
final class _EventLog {
  late final StreamSubscription<int> _subscription;

  /// Each event, as `value 1` or `error _ReadFailure`.
  final List<String> entries = [];

  _EventLog(Stream<int> stream) {
    _subscription = stream.listen(
      (value) => entries.add('value $value'),
      onError: (Object error) => entries.add('error ${error.runtimeType}'),
    );
  }

  Future<void> cancel() => _subscription.cancel();
}
