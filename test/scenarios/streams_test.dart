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

import '../support/recorder.dart';

void main() {
  test('a late subscriber gets the value now first', () async {
    // Arrange
    final count = ObservableInt(value: 0);
    count
      ..increment()
      ..increment();

    // Act
    final recorder = Recorder(count.stream);
    await Recorder.flush();

    // Assert
    expect(recorder.values, [2]);
  });

  test('every subscriber gets the same values in the same order', () async {
    // Arrange
    final count = ObservableInt(value: 0);
    final recorders = [for (var i = 0; i < 3; i++) Recorder(count.stream)];

    // Act
    count
      ..increment()
      ..increment();
    await Recorder.flush();

    // Assert
    for (final recorder in recorders) {
      expect(recorder.values, [0, 1, 2]);
    }
  });

  test('values reach listeners after the change returns, never during', () async {
    // Arrange
    final count = ObservableInt(value: 0);
    final log = <String>[];
    count.stream.listen((value) => log.add('value $value'));

    // Act
    count.increment();
    log.add('changed');
    await Recorder.flush();

    // Assert
    expect(log, ['changed', 'value 0', 'value 1']);
  });

  test('changes made in one go are all delivered, none merged', () async {
    // Arrange
    final count = ObservableInt(value: 0);
    final recorder = Recorder(count.stream);

    // Act
    for (var step = 0; step < 5; step++) {
      count.increment();
    }
    await Recorder.flush();

    // Assert
    expect(recorder.values, [0, 1, 2, 3, 4, 5]);
  });

  test('the value is read at once, before any listener runs', () {
    // Arrange
    final count = ObservableInt(value: 0);

    // Act
    count.increment();

    // Assert
    expect(count.value, 1);
  });

  test('a subscriber cancelled in a listener gets nothing more', () async {
    // Arrange
    final count = ObservableInt(value: 0);
    final values = <int>[];
    late final StreamSubscription<int> subscription;
    subscription = count.stream.listen((value) {
      values.add(value);
      if (value == 1) {
        unawaited(subscription.cancel());
      }
    });

    // Act
    count
      ..increment()
      ..increment()
      ..increment();
    await Recorder.flush();

    // Assert
    expect(values, [0, 1]);
  });

  test('cancelling one subscriber leaves the others', () async {
    // Arrange
    final count = ObservableInt(value: 0);
    final kept = Recorder(count.stream);
    final dropped = Recorder(count.stream);
    await Recorder.flush();

    // Act
    await dropped.cancel();
    count.increment();
    await Recorder.flush();

    // Assert
    expect(kept.values, [0, 1]);
    expect(dropped.values, [0]);
  });

  test('a paused subscriber gets the values it missed on resume', () async {
    // Arrange
    final count = ObservableInt(value: 0);
    final values = <int>[];
    final subscription = count.stream.listen(values.add);
    await Recorder.flush();

    // Act
    subscription.pause();
    count
      ..increment()
      ..increment();
    await Recorder.flush();
    final whilePaused = [...values];
    subscription.resume();
    await Recorder.flush();

    // Assert
    expect(whilePaused, [0]);
    expect(values, [0, 1, 2]);
    await subscription.cancel();
  });

  test('a listener that throws reaches the zone and spares the others', () async {
    // Arrange
    final errors = <Object>[];
    final kept = <int>[];
    final count = ObservableInt(value: 0);

    // Act
    await runZonedGuarded(() async {
      count.stream.listen((value) {
        if (value == 1) {
          throw StateError('listener');
        }
      });
      count.stream.listen(kept.add);
      count
        ..increment()
        ..increment();
      await Recorder.flush();
    }, (error, stack) => errors.add(error));

    // Assert
    expect(errors, [isStateError]);
    expect(kept, [0, 1, 2]);
    expect(count.value, 2);
  });

  test('the stream is a broadcast stream', () {
    // Arrange
    final count = ObservableInt(value: 0);

    // Act
    final isBroadcast = count.stream.isBroadcast;

    // Assert
    expect(isBroadcast, isTrue);
  });

  test('a listener that changes the observable is not re-entered', () async {
    // Arrange
    final count = ObservableInt(value: 0);
    final log = <String>[];
    count.stream.listen((value) {
      log.add('start $value');
      if (value < 2) {
        count.increment();
      }
      log.add('end $value');
    });

    // Act
    await Recorder.flush();

    // Assert
    expect(log, ['start 0', 'end 0', 'start 1', 'end 1', 'start 2', 'end 2']);
  });

  test('rxdart operators work on the stream', () async {
    // Arrange
    final query = ObservableString();
    final lengths = query.stream.map((text) => text.length).distinct();
    final values = <int>[];
    lengths.listen(values.add);

    // Act
    query
      ..append('ab')
      ..replaceAll(from: 'a', to: 'c');
    await Recorder.flush();

    // Assert
    expect(values, [0, 2]);
  });
}
