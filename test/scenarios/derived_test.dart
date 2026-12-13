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

final class _User {
  String name;
  String email;

  _User({required this.name, required this.email});
}

void main() {
  test('map emits once per change of the part it picks', () async {
    // Arrange
    final count = ObservableInt(value: 1);
    final isEven = count.map((count) => count.isEven);
    final recorder = Recorder(isEven.stream);

    // Act
    count
      ..increment()
      ..increment(2)
      ..increment();
    await Recorder.flush();

    // Assert
    expect(recorder.values, [false, true, false]);
  });

  test('map making a new object each time emits no copy of the first', () async {
    // Arrange
    final items = ObservableList<int>([1, 2]);
    final copy = items.map((items) => items.toList());
    final recorder = Recorder(copy.stream);

    // Act
    await Recorder.flush();

    // Assert
    expect(recorder.values, hasLength(1));
  });

  test('map computes the part once at creation', () async {
    // Arrange
    final count = ObservableInt(value: 1);
    var calls = 0;

    // Act
    count.map((count) {
      calls++;
      return count;
    });
    await Recorder.flush();

    // Assert
    expect(calls, 1);
  });

  test('map follows an observable whose stream does not replay', () async {
    // Arrange
    final controller = StreamController<int>.broadcast();
    addTearDown(controller.close);
    final source = Observable(value: 1, stream: controller.stream);
    final doubled = source.map((value) => value * 2);

    // Act
    controller.add(1);
    controller.add(5);
    await Recorder.flush();

    // Assert
    expect(doubled.value, 10);
  });

  test('map follows a stream that replays an equal copy first', () async {
    // Arrange
    final source = Observable<List<int>>(
      value: [1],
      stream: Stream<List<int>>.multi((controller) => controller.add([1])),
    );
    final length = source.map((items) => items.length);
    final recorder = Recorder(length.stream);

    // Act
    await Recorder.flush();

    // Assert
    expect(recorder.values, [1]);
  });

  test('a derived value lags its source until the next microtask', () async {
    // Arrange
    final count = ObservableInt(value: 1);
    final doubled = count.map((count) => count * 2);

    // Act
    count.increment();
    final right = doubled.value;
    await Recorder.flush();

    // Assert
    expect(right, 2);
    expect(doubled.value, 4);
  });

  test('select emits only when the field it picks changes', () async {
    // Arrange
    final user = ObservableObject(
      value: _User(name: 'Ana', email: 'a@x.dev'),
    );
    final name = user.select((user) => user.name);
    final recorder = Recorder(name.stream);

    // Act
    user
      ..mutate((user) => user.email = 'b@x.dev')
      ..mutate((user) => user.name = 'Lea');
    await Recorder.flush();

    // Assert
    expect(recorder.values, ['Ana', 'Lea']);
  });

  test('a select that throws at creation throws to the caller', () {
    // Arrange
    final count = ObservableInt(value: 0);

    // Act
    void act() => count.map((count) => 1 ~/ count);

    // Assert
    expect(act, throwsA(isA<UnsupportedError>()));
  });

  test('a select that throws later reaches the zone and the value goes on', () async {
    // Arrange
    final errors = <Object>[];
    final count = ObservableInt(value: 1);
    late final ObservableDerived<int> inverse;

    // Act
    await runZonedGuarded(() async {
      inverse = count.map((count) => 100 ~/ count);
      count.value = 0;
      await Recorder.flush();
      count.value = 4;
      await Recorder.flush();
    }, (error, stack) => errors.add(error));

    // Assert
    expect(errors, hasLength(1));
    expect(inverse.value, 25);
  });

  test('a chain of 1000 maps settles on the right value', () async {
    // Arrange
    final root = ObservableInt(value: 0);
    var last = root.map((value) => value);
    for (var level = 1; level < 1000; level++) {
      last = last.map((value) => value + 1);
    }

    // Act
    root.value = 1;
    await Recorder.flush();

    // Assert
    expect(last.value, 1000);
  });

  test('closing the root of a chain closes every level', () async {
    // Arrange
    final root = ObservableInt(value: 0);
    final levels = <ObservableDerived<int>>[];
    var last = root.map((value) => value);
    levels.add(last);
    for (var level = 1; level < 50; level++) {
      last = last.map((value) => value);
      levels.add(last);
    }

    // Act
    await root.close();
    await Recorder.flush();

    // Assert
    expect(levels.every((level) => level.isClosed), isTrue);
  });

  test('a diamond shows an inconsistent value before it settles', () async {
    // Arrange
    final price = ObservableInt(value: 1);
    final doubled = price.map((price) => price * 2);
    final tripled = price.map((price) => price * 3);
    final both = doubled.combineWith(other: tripled, combine: (value, other) => '$value/$other');
    final recorder = Recorder(both.stream);

    // Act
    price.value = 2;
    await Recorder.flush();

    // Assert
    expect(recorder.values, ['2/3', '4/3', '4/6']);
    expect(both.value, '4/6');
  });

  test('a cycle through a listener runs until the value stops changing', () async {
    // Arrange
    final count = ObservableInt(value: 0, max: 5);
    final next = count.map((count) => count + 1);
    next.stream.listen((value) => count.value = value);

    // Act
    await Recorder.flush();

    // Assert
    expect(count.value, 5);
    expect(next.value, 6);
  });

  test('two maps of a single-subscription stream are refused by Dart', () {
    // Arrange
    final source = Observable(value: 0, stream: Stream<int>.value(1));
    source.map((value) => value);

    // Act
    void act() => source.map((value) => value);

    // Assert
    expect(act, throwsStateError);
  });

  test('mapItems and where follow the same source together', () async {
    // Arrange
    final items = ObservableList<int>([1, 2, 3]);
    final evens = items.where((item) => item.isEven);
    final labels = evens.mapItems((item) => '#$item');

    // Act
    items.add(4);
    await Recorder.flush();

    // Assert
    expect(labels.value, ['#2', '#4']);
  });
}
