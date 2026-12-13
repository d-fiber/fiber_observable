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

final class _Merged extends MutableObservable<int> {
  _Merged({required Stream<int> first, required Stream<int> second}) : super(0) {
    follow<int>(source: first, onValue: emit);
    follow<int>(source: second, onValue: emit);
  }

  void followAgain(Stream<int> source) => follow<int>(source: source, onValue: emit);

  @override
  void reset() => emit(initial);
}

enum _Mode { a, b }

void main() {
  test('a change after close throws a typed error', () async {
    // Arrange
    final count = ObservableInt(value: 0);
    await count.close();

    // Act
    void act() => count.increment();

    // Assert
    expect(
      act,
      throwsA(isA<ObservableClosedError>().having((error) => error.message, 'message', contains('ObservableInt'))),
    );
  });

  test('the closed error is still a StateError', () async {
    // Arrange
    final count = ObservableInt(value: 0);
    await count.close();

    // Act
    void act() => count.value = 1;

    // Assert
    expect(act, throwsStateError);
  });

  test('every kind of observable refuses a change after close', () async {
    // Arrange
    final items = ObservableList<int>();
    final prices = ObservableMap<String, int>();
    final tags = ObservableSet<int>();
    final isOn = ObservableBoolean();
    final mode = ObservableEnum(value: _Mode.a, values: _Mode.values);
    final user = ObservableObject<List<int>>(value: []);
    await Future.wait([items.close(), prices.close(), tags.close(), isOn.close(), mode.close(), user.close()]);

    // Act
    final actions = <void Function()>[
      () => items.add(1),
      () => prices['a'] = 1,
      () => tags.add(1),
      isOn.toggle,
      isOn.refresh,
      mode.next,
      () => user.mutate((list) => list.add(1)),
    ];

    // Assert
    for (final action in actions) {
      expect(action, throwsA(isA<ObservableClosedError>()));
    }
  });

  test('a change that changes nothing after close stays silent', () async {
    // Arrange
    final count = ObservableInt(value: 1);
    await count.close();

    // Act
    count.value = 1;

    // Assert
    expect(count.value, 1);
  });

  test('the value can still be read after close', () async {
    // Arrange
    final count = ObservableInt(value: 3);
    final view = count.toObservable();

    // Act
    await count.close();

    // Assert
    expect(count.value, 3);
    expect(view.value, 3);
    expect(count.isClosed, isTrue);
  });

  test('close ends the stream of every subscriber', () async {
    // Arrange
    final count = ObservableInt(value: 0);
    final first = Recorder(count.stream);
    final second = Recorder(count.stream);

    // Act
    await count.close();
    await Recorder.flush();

    // Assert
    expect(first.isDone && second.isDone, isTrue);
  });

  test('changes queued before close are delivered before the end', () async {
    // Arrange
    final count = ObservableInt(value: 0);
    final recorder = Recorder(count.stream);

    // Act
    count
      ..increment()
      ..increment();
    await count.close();
    await Recorder.flush();

    // Assert
    expect(recorder.values, [0, 1, 2]);
    expect(recorder.isDone, isTrue);
  });

  test('closing twice, or twice at once, does nothing more', () async {
    // Arrange
    final count = ObservableInt(value: 0);

    // Act
    await Future.wait([count.close(), count.close()]);
    await count.close();

    // Assert
    expect(count.isClosed, isTrue);
  });

  test('a subscriber after close gets the last value, then the end', () async {
    // Arrange
    final count = ObservableInt(value: 4);
    await count.close();

    // Act
    final recorder = Recorder(count.stream);
    await Recorder.flush();

    // Assert
    expect(recorder.values, [4]);
    expect(recorder.isDone, isTrue);
  });

  test('a value derived from a stream closes when the stream ends', () async {
    // Arrange
    final controller = StreamController<int>();
    addTearDown(controller.close);
    final value = ObservableDerived.fromStream(source: controller.stream, initial: 0);

    // Act
    controller.add(1);
    await controller.close();
    await Recorder.flush();

    // Assert
    expect(value.value, 1);
    expect(value.isClosed, isTrue);
  });

  test('closing a derived value stops listening to its source', () async {
    // Arrange
    final controller = StreamController<int>.broadcast();
    addTearDown(controller.close);
    final source = Observable(value: 0, stream: controller.stream);
    final doubled = source.map((value) => value * 2);
    final isListenedBefore = controller.hasListener;

    // Act
    await doubled.close();

    // Assert
    expect(isListenedBefore, isTrue);
    expect(controller.hasListener, isFalse);
  });

  test('closing a derived value leaves its source open', () async {
    // Arrange
    final count = ObservableInt(value: 0);
    final doubled = count.map((value) => value * 2);

    // Act
    await doubled.close();
    count.increment();

    // Assert
    expect(count.isClosed, isFalse);
    expect(count.value, 1);
  });

  test('closing a source closes its derived values', () async {
    // Arrange
    final items = ObservableList<int>([1]);
    final evens = items.where((item) => item.isEven);
    final squares = items.mapItems((item) => item * item);
    final length = items.map((items) => items.length);

    // Act
    await items.close();
    await Recorder.flush();

    // Assert
    expect(evens.isClosed && squares.isClosed && length.isClosed, isTrue);
  });

  test('a subclass may follow several streams, all cancelled on close', () async {
    // Arrange
    final first = StreamController<int>.broadcast();
    addTearDown(first.close);
    final second = StreamController<int>.broadcast();
    addTearDown(second.close);
    final merged = _Merged(first: first.stream, second: second.stream);
    final recorder = Recorder(merged.stream);

    // Act
    first.add(1);
    second.add(2);
    await Recorder.flush();
    await merged.close();

    // Assert
    expect(recorder.values, [0, 1, 2]);
    expect(first.hasListener || second.hasListener, isFalse);
  });

  test('following a stream after close throws a typed error', () async {
    // Arrange
    final merged = _Merged(first: const Stream.empty(), second: const Stream.empty());
    await merged.close();

    // Act
    void act() => merged.followAgain(Stream<int>.value(1));

    // Assert
    expect(act, throwsA(isA<ObservableClosedError>()));
  });

  test('an error of a followed stream reaches the zone and the value goes on', () async {
    // Arrange
    final errors = <Object>[];
    final controller = StreamController<int>();
    addTearDown(controller.close);
    late final ObservableDerived<int> value;

    // Act
    await runZonedGuarded(() async {
      value = ObservableDerived.fromStream(source: controller.stream, initial: 0);
      controller
        ..add(1)
        ..addError(const FormatException('source'))
        ..add(2);
      await Recorder.flush();
    }, (error, stack) => errors.add(error));

    // Assert
    expect(errors, [isFormatException]);
    expect(value.value, 2);
    expect(value.isClosed, isFalse);
  });

  test('a read-only view cannot be cast back to change the value', () {
    // Arrange
    final count = ObservableInt(value: 0);

    // Act
    final view = count.toObservable();

    // Assert
    expect(view, isNot(isA<MutableObservable<int>>()));
  });
}
