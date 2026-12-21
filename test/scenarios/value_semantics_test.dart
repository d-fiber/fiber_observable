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

import 'package:fiber_observable/fiber_observable.dart';
import 'package:meta/meta.dart';
import 'package:test/test.dart';

import '../support/recorder.dart';

@immutable
final class _Point {
  final int x;

  // ignore: prefer_const_constructors_in_immutables, two _Point(1) stay distinct.
  _Point(this.x);

  @override
  bool operator ==(Object other) => other is _Point && other.x == x;

  @override
  int get hashCode => x.hashCode;
}

final class _Counter {
  int count = 0;
}

void main() {
  test('setting an equal value emits nothing', () async {
    // Arrange
    final name = ObservableString('Ana');
    final recorder = Recorder(name.stream);

    // Act
    name.value = 'Ana';
    name.update((name) => name);
    await Recorder.flush();

    // Assert
    expect(recorder.values, ['Ana']);
  });

  test('distinct false emits every value set, equal or not', () async {
    // Arrange
    final ticks = ObservableInt(value: 0, isDistinct: false);
    final recorder = Recorder(ticks.stream);

    // Act
    ticks
      ..value = 0
      ..value = 0;
    await Recorder.flush();

    // Assert
    expect(recorder.values, [0, 0, 0]);
  });

  test('NaN set again emits nothing, as the value held is NaN', () async {
    // Arrange
    final ratio = ObservableDouble(value: double.nan);
    final recorder = Recorder(ratio.stream);

    // Act
    ratio
      ..value = double.nan
      ..value = double.nan;
    await Recorder.flush();

    // Assert
    expect(recorder.values, hasLength(1));
    expect(ratio.value.isNaN, isTrue);
  });

  test('NaN replacing a number is emitted once', () async {
    // Arrange
    final ratio = ObservableDouble(value: 1);
    final recorder = Recorder(ratio.stream);

    // Act
    ratio
      ..value = double.nan
      ..value = double.nan;
    await Recorder.flush();

    // Assert
    expect(recorder.values, hasLength(2));
    expect(recorder.values.last.isNaN, isTrue);
  });

  test('-0.0 equals 0.0, so it replaces neither the value nor emits', () async {
    // Arrange
    final offset = ObservableDouble(value: 0);
    final recorder = Recorder(offset.stream);

    // Act
    offset.value = -0.0;
    await Recorder.flush();

    // Assert
    expect(recorder.values, [0.0]);
    expect(offset.value.isNegative, isFalse);
  });

  test('an equal but distinct instance emits nothing and keeps the first', () {
    // Arrange
    final first = _Point(1);
    final point = ObservableObject(value: first);

    // Act
    point.value = _Point(1);

    // Assert
    expect(point.value, same(first));
  });

  test('a mutable object changed in place is seen only through mutate', () async {
    // Arrange
    final counter = ObservableObject(value: _Counter());
    final recorder = Recorder(counter.stream);

    // Act
    counter.value.count++;
    counter.value = counter.value;
    await Recorder.flush();
    final emittedBeforeMutate = recorder.values.length;
    counter.mutate((counter) => counter.count++);
    await Recorder.flush();

    // Assert
    expect(emittedBeforeMutate, 1);
    expect(recorder.values, hasLength(2));
    expect(counter.value.count, 2);
  });

  test('refresh emits the value again even when distinct', () async {
    // Arrange
    final isOn = ObservableBoolean(true);
    final recorder = Recorder(isOn.stream);

    // Act
    isOn
      ..refresh()
      ..refresh();
    await Recorder.flush();

    // Assert
    expect(recorder.values, [true, true, true]);
  });

  test('reset to a value already held emits nothing', () async {
    // Arrange
    final query = ObservableString('a');
    final recorder = Recorder(query.stream);

    // Act
    query
      ..append('b')
      ..reset()
      ..reset();
    await Recorder.flush();

    // Assert
    expect(recorder.values, ['a', 'ab', 'a']);
  });

  test('a nullable cleared twice emits once', () async {
    // Arrange
    final selected = ObservableObjectOrNull<String>(value: 'job');
    final recorder = Recorder(selected.stream);

    // Act
    selected
      ..clear()
      ..clear();
    await Recorder.flush();

    // Assert
    expect(recorder.values, ['job', null]);
    expect(selected.valueOr('none'), 'none');
  });

  test('a string trimmed or replaced to the same text emits nothing', () async {
    // Arrange
    final text = ObservableString('abc');
    final recorder = Recorder(text.stream);

    // Act
    text
      ..trim()
      ..replaceAll(from: 'x', to: 'y')
      ..append('')
      ..prepend('');
    await Recorder.flush();

    // Assert
    expect(recorder.values, ['abc']);
  });

  test('a boolean set to what it holds emits nothing', () async {
    // Arrange
    final isOn = ObservableBoolean();
    final recorder = Recorder(isOn.stream);

    // Act
    isOn
      ..set(false)
      ..toggle()
      ..toggle();
    await Recorder.flush();

    // Assert
    expect(recorder.values, [false, true, false]);
  });
}
