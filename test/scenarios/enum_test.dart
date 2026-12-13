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

enum _Tab { home, search, profile }

enum _Only { one }

void main() {
  test('next wraps from the last value to the first', () {
    // Arrange
    final tab = ObservableEnum(value: _Tab.profile, values: _Tab.values);

    // Act
    tab.next();

    // Assert
    expect(tab.value, _Tab.home);
  });

  test('previous wraps from the first value to the last', () {
    // Arrange
    final tab = ObservableEnum(value: _Tab.home, values: _Tab.values);

    // Act
    tab.previous();

    // Assert
    expect(tab.value, _Tab.profile);
  });

  test('next without wrap stays on the last value and emits nothing', () async {
    // Arrange
    final tab = ObservableEnum(value: _Tab.profile, values: _Tab.values);
    final recorder = Recorder(tab.stream);

    // Act
    tab.next(false);
    await Recorder.flush();

    // Assert
    expect(recorder.values, [_Tab.profile]);
  });

  test('previous without wrap stays on the first value', () {
    // Arrange
    final tab = ObservableEnum(value: _Tab.home, values: _Tab.values);

    // Act
    tab.previous(false);

    // Assert
    expect(tab.value, _Tab.home);
  });

  test('a full turn of next comes back to the start', () async {
    // Arrange
    final tab = ObservableEnum(value: _Tab.search, values: _Tab.values);
    final recorder = Recorder(tab.stream);

    // Act
    for (var step = 0; step < _Tab.values.length; step++) {
      tab.next();
    }
    await Recorder.flush();

    // Assert
    expect(recorder.values, [_Tab.search, _Tab.profile, _Tab.home, _Tab.search]);
  });

  test('an enum of one value never moves and never emits', () async {
    // Arrange
    final only = ObservableEnum(value: _Only.one, values: _Only.values);
    final recorder = Recorder(only.stream);

    // Act
    only
      ..next()
      ..previous()
      ..next(false)
      ..previous(false);
    await Recorder.flush();

    // Assert
    expect(recorder.values, [_Only.one]);
    expect(only.isFirst && only.isLast, isTrue);
  });

  test('a subset of values is gone through in its own order', () {
    // Arrange
    final tab = ObservableEnum(value: _Tab.profile, values: const [_Tab.profile, _Tab.home]);

    // Act
    tab.next();
    final afterNext = tab.value;
    tab.next();

    // Assert
    expect(afterNext, _Tab.home);
    expect(tab.value, _Tab.profile);
  });

  test('empty values are refused with a typed error', () {
    // Arrange
    ObservableEnum<_Tab> build() => ObservableEnum(value: _Tab.home, values: const []);

    // Act
    final act = build;

    // Assert
    expect(act, throwsA(isA<ObservableInvalidValuesError>()));
  });

  test('a value listed twice is refused with a typed error', () {
    // Arrange
    ObservableEnum<_Tab> build() => ObservableEnum(value: _Tab.home, values: const [_Tab.home, _Tab.search, _Tab.home]);

    // Act
    final act = build;

    // Assert
    expect(act, throwsA(isA<ObservableInvalidValuesError>()));
  });

  test('a first value missing from the values is refused', () {
    // Arrange
    ObservableEnum<_Tab> build() => ObservableEnum(value: _Tab.search, values: const [_Tab.home, _Tab.profile]);

    // Act
    final act = build;

    // Assert
    expect(act, throwsA(isA<ObservableUnlistedValueError>().having((error) => error.value, 'value', _Tab.search)));
  });

  test('setting a value missing from the values is refused, the value kept', () {
    // Arrange
    final tab = ObservableEnum(value: _Tab.home, values: const [_Tab.home, _Tab.profile]);

    // Act
    void act() => tab.value = _Tab.search;

    // Assert
    expect(act, throwsA(isA<ObservableUnlistedValueError>()));
    expect(tab.value, _Tab.home);
  });

  test('the values given are copied and cannot be changed', () {
    // Arrange
    final given = [_Tab.home, _Tab.search];
    final tab = ObservableEnum(value: _Tab.home, values: given);

    // Act
    given.add(_Tab.profile);

    // Assert
    expect(tab.values, [_Tab.home, _Tab.search]);
    expect(() => tab.values.add(_Tab.profile), throwsUnsupportedError);
  });

  test('update and reset go through the value check', () {
    // Arrange
    final tab = ObservableEnum(value: _Tab.home, values: const [_Tab.home, _Tab.profile]);

    // Act
    void act() => tab.update((tab) => _Tab.search);
    tab
      ..next()
      ..reset();

    // Assert
    expect(act, throwsA(isA<ObservableUnlistedValueError>()));
    expect(tab.value, _Tab.home);
  });
}
