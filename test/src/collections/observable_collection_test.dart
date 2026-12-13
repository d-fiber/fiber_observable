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
  test('every collection is an observable collection', () {
    // Arrange
    final collections = <ObservableCollection<Object>>[
      ObservableList<int>(),
      ObservableMap<String, int>(),
      ObservableSet<int>(),
    ];

    // Act
    final lengths = [for (final collection in collections) collection.length];

    // Assert
    expect(lengths, [0, 0, 0]);
    expect(collections.every((collection) => collection.isEmpty), isTrue);
  });

  test('isEmpty and isNotEmpty follow the length', () {
    // Arrange
    final items = ObservableList<int>();

    // Act
    items.add(1);

    // Assert
    expect(items.length, 1);
    expect(items.isEmpty, isFalse);
    expect(items.isNotEmpty, isTrue);
  });

  test('setting the value keeps a copy the caller cannot change', () {
    // Arrange
    final items = ObservableList<int>();
    final given = [1, 2];

    // Act
    items.value = given;
    given.add(3);

    // Assert
    expect(items.value, [1, 2]);
    expect(() => items.value.add(4), throwsUnsupportedError);
  });

  test('modify emits several changes once', () async {
    // Arrange
    final items = ObservableList<int>([3, 1]);
    final recorder = Recorder(items.stream);

    // Act
    items.modify(
      (contents) => contents
        ..add(2)
        ..sort(),
    );
    await Recorder.flush();

    // Assert
    expect(recorder.values, [
      [3, 1],
      [1, 2, 3],
    ]);
  });

  test('a change that leaves the contents as they were emits nothing', () async {
    // Arrange
    final scores = ObservableMap<String, int>({'ana': 3});
    final recorder = Recorder(scores.stream);

    // Act
    scores
      ..modify((entries) => entries['ana'] = 3)
      ..value = {'ana': 3};
    await Recorder.flush();

    // Assert
    expect(recorder.values, [
      {'ana': 3},
    ]);
  });

  test('reset emits the first contents once', () async {
    // Arrange
    final tags = ObservableSet<String>({'a'})..add('b');
    final recorder = Recorder(tags.stream);

    // Act
    tags
      ..reset()
      ..reset();
    await Recorder.flush();

    // Assert
    expect(recorder.values, [
      {'a', 'b'},
      {'a'},
    ]);
  });

  test('a change inside modify throws a reentrant change error', () {
    // Arrange
    final items = ObservableList<int>();

    // Act
    void changeInside() => items.modify((contents) => items.add(1));

    // Assert
    expect(changeInside, throwsA(isA<ObservableReentrantChangeError>()));
    expect(items.value, isEmpty);
  });
}
