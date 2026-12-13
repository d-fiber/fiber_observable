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

enum _Sort { newest, oldest, popular }

void main() {
  test('an enum or null starts on null', () {
    // Arrange
    final sort = ObservableEnumOrNull(values: _Sort.values);

    // Act
    final value = sort.value;

    // Assert
    expect(value, isNull);
    expect(sort.isFirst, isFalse);
    expect(sort.isLast, isFalse);
  });

  test('next and previous do nothing while the value is null', () async {
    // Arrange
    final sort = ObservableEnumOrNull(values: _Sort.values);
    final recorder = Recorder(sort.stream);

    // Act
    sort
      ..next()
      ..previous();
    await Recorder.flush();

    // Assert
    expect(sort.value, isNull);
    expect(recorder.values, [null]);
  });

  test('next and previous go through the values', () {
    // Arrange
    final sort = ObservableEnumOrNull(value: _Sort.popular, values: _Sort.values);

    // Act
    sort.next();
    final wrapped = sort.value;
    sort.previous(false);

    // Assert
    expect(wrapped, _Sort.newest);
    expect(sort.value, _Sort.newest);
    expect(sort.isFirst, isTrue);
  });

  test('a value its values do not list throws, null does not', () {
    // Arrange
    final sort = ObservableEnumOrNull(value: _Sort.newest, values: const [_Sort.newest, _Sort.oldest]);

    // Act
    void act() => sort.value = _Sort.popular;
    sort.clear();

    // Assert
    expect(act, throwsA(isA<ObservableUnlistedValueError>()));
    expect(sort.value, isNull);
  });

  test('empty values or a first value they do not list throw', () {
    // Arrange
    ObservableEnumOrNull<_Sort> empty() => ObservableEnumOrNull<_Sort>(values: const []);
    ObservableEnumOrNull<_Sort> unlisted() => ObservableEnumOrNull(value: _Sort.popular, values: const [_Sort.newest]);

    // Act
    final acts = [empty, unlisted];

    // Assert
    expect(acts.first, throwsA(isA<ObservableInvalidValuesError>()));
    expect(acts.last, throwsA(isA<ObservableUnlistedValueError>()));
  });
}
