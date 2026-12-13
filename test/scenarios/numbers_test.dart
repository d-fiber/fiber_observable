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

import '../support/recorder.dart';

void main() {
  test('min greater than max is refused with a typed error', () {
    // Arrange
    ObservableInt build() => ObservableInt(value: 5, min: 9, max: 1);

    // Act
    final act = build;

    // Assert
    expect(
      act,
      throwsA(
        isA<ObservableInvalidBoundsError>()
            .having((error) => error.min, 'min', 9)
            .having((error) => error.max, 'max', 1),
      ),
    );
  });

  test('a NaN bound is refused with a typed error', () {
    // Arrange
    ObservableDouble build() => ObservableDouble(value: 0, min: double.nan);

    // Act
    final act = build;

    // Assert
    expect(act, throwsA(isA<ObservableInvalidBoundsError>()));
  });

  test('NaN given to a bounded number is refused, the value kept', () {
    // Arrange
    final volume = ObservableDouble(value: 0.5, min: 0, max: 1);

    // Act
    void act() => volume.value = double.nan;

    // Assert
    expect(act, throwsA(isA<ObservableNotANumberError>()));
    expect(volume.value, 0.5);
  });

  test('NaN as the first value of a bounded number is refused', () {
    // Arrange
    ObservableDouble build() => ObservableDouble(value: double.nan, max: 1);

    // Act
    final act = build;

    // Assert
    expect(act, throwsA(isA<ObservableNotANumberError>()));
  });

  test('NaN is kept by a number without bounds', () {
    // Arrange
    final ratio = ObservableDouble(value: 1);

    // Act
    ratio.value = 0 / 0;

    // Assert
    expect(ratio.value.isNaN, isTrue);
  });

  test('min equal to max holds a single value', () async {
    // Arrange
    final fixed = ObservableInt(value: 3, min: 4, max: 4);
    final recorder = Recorder(fixed.stream);

    // Act
    fixed
      ..increment()
      ..decrement(100);
    await Recorder.flush();

    // Assert
    expect(recorder.values, [4]);
    expect(fixed.isAtMin && fixed.isAtMax, isTrue);
  });

  test('pushing past a bound emits the bound once', () async {
    // Arrange
    final quantity = ObservableInt(value: 8, min: 1, max: 9);
    final recorder = Recorder(quantity.stream);

    // Act
    quantity
      ..increment(5)
      ..increment()
      ..value = 1000;
    await Recorder.flush();

    // Assert
    expect(recorder.values, [8, 9]);
  });

  test('infinite bounds keep every finite value', () {
    // Arrange
    final value = ObservableDouble(value: 0, min: double.negativeInfinity, max: double.infinity);

    // Act
    value.value = 1e308;

    // Assert
    expect(value.value, 1e308);
  });

  test('infinity is brought back to a finite bound', () {
    // Arrange
    final value = ObservableDouble(value: 0, max: 10);

    // Act
    value.value = double.infinity;

    // Assert
    expect(value.value, 10);
  });

  test('-0.0 below a lower bound of 0 counts as the bound', () {
    // Arrange
    final value = ObservableDouble(value: 1, min: 0);

    // Act
    value.value = -0.0;

    // Assert
    expect(value.isAtMin, isTrue);
  });

  test('a num holding 1 takes 1.0 as equal and keeps the int', () async {
    // Arrange
    final amount = ObservableNum(value: 1);
    final recorder = Recorder(amount.stream);

    // Act
    amount.value = 1.0;
    await Recorder.flush();

    // Assert
    expect(recorder.values, [1]);
    expect(amount.value, isA<int>());
  });

  test('a num changes from whole to decimal and back', () {
    // Arrange
    final amount = ObservableNum(value: 1, min: 0, max: 2);

    // Act
    amount.increment(0.5);
    final decimal = amount.value;
    amount.increment(0.5);

    // Assert
    expect(decimal, 1.5);
    expect(amount.value, 2.0);
    expect(amount.isAtMax, isTrue);
  });

  test('an int past the largest int wraps around without bounds', () {
    // Arrange
    final largest = int.parse('9223372036854775807');
    final count = ObservableInt(value: largest);

    // Act
    count.increment();

    // Assert
    expect(count.value, isNegative);
  }, testOn: 'vm');

  test('a bounded int past the largest int is brought to its lower bound', () {
    // Arrange
    final largest = int.parse('9223372036854775807');
    final count = ObservableInt(value: largest, min: 0);

    // Act
    count.increment();

    // Assert
    expect(count.value, 0);
  }, testOn: 'vm');

  test('a negative step goes the other way and still stops at a bound', () {
    // Arrange
    final quantity = ObservableInt(value: 5, min: 1, max: 9);

    // Act
    quantity.increment(-10);

    // Assert
    expect(quantity.value, 1);
  });

  test('double steps add up with the usual rounding of doubles', () {
    // Arrange
    final value = ObservableDouble(value: 0);

    // Act
    for (var step = 0; step < 3; step++) {
      value.increment(0.1);
    }

    // Assert
    expect(value.value, isNot(0.3));
    expect(value.value, closeTo(0.3, 1e-12));
  });

  test('reset gives back the first value as it was brought in bounds', () {
    // Arrange
    final quantity = ObservableInt(value: 42, min: 1, max: 9);

    // Act
    quantity
      ..decrement(3)
      ..reset();

    // Assert
    expect(quantity.initial, 9);
    expect(quantity.value, 9);
  });
}
