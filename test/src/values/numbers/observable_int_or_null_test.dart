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
import 'package:test/test.dart';

import '../../../support/recorder.dart';

void main() {
  test('an int or null starts on null, even with bounds', () {
    // Arrange
    final rating = ObservableIntOrNull(min: 1, max: 5);

    // Act
    final value = rating.value;

    // Assert
    expect(value, isNull);
    expect(rating.isAtMin, isFalse);
    expect(rating.isAtMax, isFalse);
  });

  test('increment and decrement do nothing while the value is null', () async {
    // Arrange
    final rating = ObservableIntOrNull(min: 1, max: 5);
    final recorder = Recorder(rating.stream);

    // Act
    rating
      ..increment()
      ..decrement(2);
    await Recorder.flush();

    // Assert
    expect(rating.value, isNull);
    expect(recorder.values, [null]);
  });

  test('a value is clamped between the bounds', () {
    // Arrange
    final rating = ObservableIntOrNull(value: 9, min: 1, max: 5);

    // Act
    final first = rating.value;
    rating.value = -3;

    // Assert
    expect(first, 5);
    expect(rating.value, 1);
    expect(rating.isAtMin, isTrue);
  });

  test('increment stops at max and clear sets null', () {
    // Arrange
    final rating = ObservableIntOrNull(value: 4, max: 5);

    // Act
    rating.increment(3);
    final isAtMax = rating.isAtMax;
    rating.clear();

    // Assert
    expect(isAtMax, isTrue);
    expect(rating.value, isNull);
  });

  test('bounds that leave no room throw', () {
    // Arrange
    ObservableIntOrNull create() => ObservableIntOrNull(min: 5, max: 1);

    // Act
    final act = create;

    // Assert
    expect(act, throwsA(isA<ObservableInvalidBoundsError>()));
  });

  test('distinct false emits each value set', () async {
    // Arrange
    final ticks = ObservableIntOrNull(value: 1, isDistinct: false);
    final recorder = Recorder(ticks.stream);

    // Act
    ticks.value = 1;
    await Recorder.flush();

    // Assert
    expect(recorder.values, [1, 1]);
  });
}
