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
  test('each mutating method emits exactly once per real change', () async {
    // Arrange
    final tags = ObservableSet<String>();
    final recorder = Recorder(tags.stream);

    // Act
    tags
      ..add('a')
      ..addAll(['b', 'c'])
      ..remove('a')
      ..removeAll(['b'])
      ..toggle('d')
      ..toggle('c')
      ..removeWhere((tag) => tag == 'd')
      ..modify((set) => set.add('e'))
      ..clear();
    await Recorder.flush();

    // Assert
    expect(recorder.values, [
      <String>{},
      {'a'},
      {'a', 'b', 'c'},
      {'b', 'c'},
      {'c'},
      {'c', 'd'},
      {'d'},
      <String>{},
      {'e'},
      <String>{},
    ]);
  });

  test('operations that change nothing emit nothing', () async {
    // Arrange
    final tags = ObservableSet<String>({'a', 'b'});
    final recorder = Recorder(tags.stream);

    // Act
    final isAdded = tags.add('a');
    final isRemoved = tags.remove('z');
    tags
      ..addAll(['a', 'b', 'a'])
      ..removeAll(['z'])
      ..removeWhere((_) => false)
      ..modify((_) {})
      ..value = {'b', 'a'};
    await Recorder.flush();

    // Assert
    expect(isAdded, isFalse);
    expect(isRemoved, isFalse);
    expect(recorder.values, hasLength(1));
  });

  test('a new order of the same items keeps the order held', () {
    // Arrange
    final tags = ObservableSet<int>({1, 2});

    // Act
    tags.value = {2, 1};

    // Assert
    expect(tags.value, orderedEquals([1, 2]));
  });

  test('an item removed then added again goes to the end', () {
    // Arrange
    final tags = ObservableSet<int>({1, 2, 3});

    // Act
    tags
      ..toggle(1)
      ..toggle(1);

    // Assert
    expect(tags.value, orderedEquals([2, 3, 1]));
  });

  test('duplicates given at creation are kept once', () {
    // Arrange
    final given = [1, 1, 2];

    // Act
    final tags = ObservableSet<int>(given);

    // Assert
    expect(tags.length, 2);
  });

  test('a value handed out cannot change the set', () {
    // Arrange
    final tags = ObservableSet<int>({1});

    // Act
    void act() => tags.value.add(2);

    // Assert
    expect(act, throwsUnsupportedError);
    expect(tags.value, {1});
  });

  test('a change nested in the test of removeWhere is refused', () {
    // Arrange
    final tags = ObservableSet<int>({1, 2});

    // Act
    void act() => tags.removeWhere((tag) {
      tags.add(3);
      return tag == 1;
    });

    // Assert
    expect(act, throwsA(isA<ObservableReentrantChangeError>()));
    expect(tags.value, {1, 2});
  });

  test('a set of 100 000 items toggles in time', () {
    // Arrange
    final tags = ObservableSet<int>(List<int>.generate(100000, (i) => i));
    final stopwatch = Stopwatch()..start();

    // Act
    for (var round = 0; round < 10; round++) {
      tags.toggle(round);
    }
    stopwatch.stop();

    // Assert
    expect(tags.length, 99990);
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 3)));
  });
}
