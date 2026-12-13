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
import 'package:fiber_observable/src/values/observable_value.dart';
import 'package:test/test.dart';

import '../../support/recorder.dart';

void main() {
  test('setting a value emits it after the value now', () async {
    // Arrange
    final isReachable = ObservableValue(value: false);
    final recorder = Recorder(isReachable.stream);

    // Act
    isReachable.value = true;
    await Recorder.flush();

    // Assert
    expect(recorder.values, [false, true]);
    expect(isReachable.value, isTrue);
  });

  test('setting the value now emits nothing', () async {
    // Arrange
    final count = ObservableValue(value: 1);
    final recorder = Recorder(count.stream);

    // Act
    count.value = 1;
    await Recorder.flush();

    // Assert
    expect(recorder.values, [1]);
  });

  test('a value that is not distinct emits each value set', () async {
    // Arrange
    final count = ObservableValue(value: 1, isDistinct: false);
    final recorder = Recorder(count.stream);

    // Act
    count.value = 1;
    await Recorder.flush();

    // Assert
    expect(recorder.values, [1, 1]);
  });

  test('update sets what the change makes of the value now', () {
    // Arrange
    final count = ObservableValue(value: 2);

    // Act
    count.update((value) => value * 10);

    // Assert
    expect(count.value, 20);
  });

  test('refresh emits the value now again', () async {
    // Arrange
    final names = ObservableValue(value: ['a']);
    final recorder = Recorder(names.stream);

    // Act
    names.refresh();
    await Recorder.flush();

    // Assert
    expect(recorder.values, hasLength(2));
  });

  test('reset gives back the first value', () {
    // Arrange
    final count = ObservableValue(value: 3);
    count.value = 8;

    // Act
    count.reset();

    // Assert
    expect(count.value, 3);
  });

  test('fromStream follows the values of its stream', () async {
    // Arrange
    final source = ObservableValue(value: 1);
    final copy = ObservableValue.fromStream(source: source.stream, initial: 0);

    // Act
    await Recorder.flush();
    source.value = 2;
    await Recorder.flush();

    // Assert
    expect(copy.value, 2);
  });

  test('toObservable follows the value without the means to change it', () async {
    // Arrange
    final isReachable = ObservableValue(value: false);
    final isReachableObserved = isReachable.toObservable();

    // Act
    isReachable.value = true;

    // Assert
    expect(isReachableObserved.value, isTrue);
    expect(isReachableObserved, isNot(isA<MutableObservable<bool>>()));
  });

  test('close ends the stream, and a change after it throws', () async {
    // Arrange
    final count = ObservableValue(value: 0);
    final recorder = Recorder(count.stream);

    // Act
    await count.close();
    await Recorder.flush();

    // Assert
    expect(recorder.isDone, isTrue);
    expect(count.isClosed, isTrue);
    expect(() => count.value = 1, throwsStateError);
  });
}
