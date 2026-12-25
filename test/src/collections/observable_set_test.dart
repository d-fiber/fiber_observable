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

import '../../support/recorder.dart';

void main() {
  test('a set changes item by item', () async {
    // Arrange
    final selection = ObservableSet<String>({'a'});
    final recorder = Recorder(selection.stream);

    // Act
    final isAddedAgain = selection.add('a');
    selection
      ..toggle('b')
      ..addAll(['c', 'd'])
      ..removeAll(['d'])
      ..remove('a');
    await Recorder.flush();

    // Assert
    expect(isAddedAgain, isFalse);
    expect(selection.value, {'b', 'c'});
    expect(recorder.values.first, {'a'});
    expect(() => selection.value.add('x'), throwsUnsupportedError);
  });

  test('reset gives back the first items', () {
    // Arrange
    final tags = ObservableSet<String>({'a'})..add('b');

    // Act
    tags.reset();

    // Assert
    expect(tags.value, {'a'});
  });

  test('a set holding NaN set again to the same items emits nothing', () async {
    // Arrange
    final readings = ObservableSet<double>([1, double.nan]);
    final recorder = Recorder(readings.stream);
    await Recorder.flush();

    // Act
    readings.value = {1, double.nan};
    await Recorder.flush();

    // Assert
    expect(recorder.values, hasLength(1));
  });
}
