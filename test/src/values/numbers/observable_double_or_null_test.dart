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

void main() {
  test('a double or null starts on null', () {
    // Arrange
    final volume = ObservableDoubleOrNull(min: 0, max: 1);

    // Act
    volume.increment(0.5);

    // Assert
    expect(volume.value, isNull);
    expect(volume.valueOr(0.3), 0.3);
  });

  test('a value is moved and clamped', () {
    // Arrange
    final volume = ObservableDoubleOrNull(value: 0.5, min: 0, max: 1);

    // Act
    volume.increment(0.25);
    final raised = volume.value;
    volume.decrement(2);

    // Assert
    expect(raised, 0.75);
    expect(volume.value, 0);
    expect(volume.isAtMin, isTrue);
  });

  test('NaN while a bound is given throws', () {
    // Arrange
    final volume = ObservableDoubleOrNull(min: 0);

    // Act
    void act() => volume.value = double.nan;

    // Assert
    expect(act, throwsA(isA<ObservableNotANumberError>()));
  });
}
