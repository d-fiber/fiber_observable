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

enum _Mode { list, grid }

void main() {
  test('each error names its class and explains the fix', () {
    // Arrange
    final errors = <ObservableError>[
      ObservableClosedError(ObservableInt),
      ObservableReentrantChangeError(ObservableList),
      ObservableInvalidBoundsError(min: 2, max: 1),
      ObservableNotANumberError(min: 0, max: null),
      ObservableInvalidValuesError(const <Enum>[]),
      ObservableUnlistedValueError(value: _Mode.grid, values: [_Mode.list]),
    ];

    // Act
    final names = [for (final error in errors) error.toString().split(':')];

    // Assert
    expect(
      [for (final name in names) name.first],
      [
        'ObservableClosedError',
        'ObservableReentrantChangeError',
        'ObservableInvalidBoundsError',
        'ObservableNotANumberError',
        'ObservableInvalidValuesError',
        'ObservableUnlistedValueError',
      ],
    );
    expect([for (final error in errors) error.runtimeType.toString()], [for (final name in names) name.first]);
  });

  test('an error of the closed observable says which type it was', () {
    // Arrange
    final error = ObservableClosedError(ObservableInt);

    // Act
    final message = error.message;

    // Assert
    expect(message, startsWith('This ObservableInt was closed'));
  });

  test('a switch over the errors covers every case', () {
    // Arrange
    final ObservableError error = ObservableInvalidBoundsError(min: 3, max: 1);

    // Act
    final fix = switch (error) {
      ObservableClosedError() => 'close later',
      ObservableReentrantChangeError() => 'change after',
      ObservableInvalidBoundsError(:final min, :final max) => 'swap $min $max',
      ObservableNotANumberError() => 'check the computation',
      ObservableInvalidValuesError() => 'list each value once',
      ObservableUnlistedValueError() => 'add the value',
    };

    // Assert
    expect(fix, 'swap 3 1');
  });
}
