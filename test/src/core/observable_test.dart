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
  test('an observable built by hand gives its value and its stream', () {
    // Arrange
    final stream = Stream<int>.value(2);

    // Act
    final observable = Observable(value: 1, stream: stream);

    // Assert
    expect(observable.value, 1);
    expect(observable.stream, same(stream));
  });

  test('a constant observable gives its value, and a stream that ends with no value', () async {
    // Arrange
    const observable = Observable.constant(3);

    // Act
    final values = await observable.stream.toList();

    // Assert
    expect(observable.value, 3);
    expect(values, isEmpty);
  });

  test('two constant observables of the same value are the same constant', () {
    // Arrange
    const first = Observable.constant('a');

    // Act
    const second = Observable.constant('a');

    // Assert
    expect(identical(first, second), isTrue);
  });
}
