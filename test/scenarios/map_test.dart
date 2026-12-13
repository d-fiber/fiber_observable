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
    final prices = ObservableMap<String, int>();
    final recorder = Recorder(prices.stream);

    // Act
    prices['a'] = 1;
    prices
      ..addAll({'b': 2, 'c': 3})
      ..putIfAbsent(key: 'd', ifAbsent: () => 4)
      ..update(key: 'a', change: (price) => price + 10)
      ..update(key: 'e', change: (price) => price, ifAbsent: () => 5)
      ..remove('b')
      ..removeWhere((key, price) => price > 4)
      ..modify((map) => map['f'] = 6)
      ..clear();
    await Recorder.flush();

    // Assert
    expect(recorder.values, [
      <String, int>{},
      {'a': 1},
      {'a': 1, 'b': 2, 'c': 3},
      {'a': 1, 'b': 2, 'c': 3, 'd': 4},
      {'a': 11, 'b': 2, 'c': 3, 'd': 4},
      {'a': 11, 'b': 2, 'c': 3, 'd': 4, 'e': 5},
      {'a': 11, 'c': 3, 'd': 4, 'e': 5},
      {'c': 3, 'd': 4},
      {'c': 3, 'd': 4, 'f': 6},
      <String, int>{},
    ]);
  });

  test('operations that change nothing emit nothing', () async {
    // Arrange
    final prices = ObservableMap<String, int>({'a': 1, 'b': 2});
    final recorder = Recorder(prices.stream);

    // Act
    prices['a'] = 1;
    final existing = prices.putIfAbsent(key: 'a', ifAbsent: () => 9);
    final missing = prices.remove('z');
    prices
      ..addAll(const {})
      ..addAll({'b': 2})
      ..removeWhere((key, price) => false)
      ..update(key: 'a', change: (price) => price)
      ..value = {'b': 2, 'a': 1};
    await Recorder.flush();

    // Assert
    expect(existing, 1);
    expect(missing, isNull);
    expect(recorder.values, hasLength(1));
  });

  test('a new order of the same entries keeps the order held', () {
    // Arrange
    final prices = ObservableMap<String, int>({'a': 1, 'b': 2});

    // Act
    prices.value = {'b': 2, 'a': 1};

    // Assert
    expect(prices.value.keys, ['a', 'b']);
  });

  test('update of a missing key without ifAbsent throws and changes nothing', () {
    // Arrange
    final prices = ObservableMap<String, int>({'a': 1});

    // Act
    void act() => prices.update(key: 'z', change: (price) => price);

    // Assert
    expect(act, throwsArgumentError);
    expect(prices.value, {'a': 1});
  });

  test('a null value and a missing key read the same', () {
    // Arrange
    final notes = ObservableMap<String, String?>({'a': null});

    // Act
    final present = notes['a'];
    final absent = notes['z'];

    // Assert
    expect(present, absent);
    expect(notes.containsKey('a'), isTrue);
    expect(notes.containsKey('z'), isFalse);
  });

  test('a value handed out cannot change the map', () {
    // Arrange
    final prices = ObservableMap<String, int>({'a': 1});

    // Act
    void act() => prices.value['b'] = 2;

    // Assert
    expect(act, throwsUnsupportedError);
    expect(prices.value, {'a': 1});
  });

  test('the map given at creation is copied', () {
    // Arrange
    final given = {'a': 1};
    final prices = ObservableMap<String, int>(given);

    // Act
    given['b'] = 2;

    // Assert
    expect(prices.value, {'a': 1});
  });

  test('a change nested in putIfAbsent is refused instead of lost', () {
    // Arrange
    final prices = ObservableMap<String, int>();

    // Act
    void act() => prices.putIfAbsent(
      key: 'a',
      ifAbsent: () {
        prices['b'] = 1;
        return 2;
      },
    );

    // Assert
    expect(act, throwsA(isA<ObservableReentrantChangeError>()));
    expect(prices.value, isEmpty);
  });

  test('a change nested in update is refused', () {
    // Arrange
    final prices = ObservableMap<String, int>({'a': 1});

    // Act
    void act() => prices.update(
      key: 'a',
      change: (price) {
        prices.remove('a');
        return price;
      },
    );

    // Assert
    expect(act, throwsA(isA<ObservableReentrantChangeError>()));
    expect(prices.value, {'a': 1});
  });

  test('watch follows one key, ignores the others, and sees it removed', () async {
    // Arrange
    final prices = ObservableMap<String, int>({'eur': 1});
    final euro = prices.watch('eur');
    final recorder = Recorder(euro.stream);

    // Act
    prices['usd'] = 2;
    prices['eur'] = 3;
    prices.remove('eur');
    prices['eur'] = 4;
    await Recorder.flush();

    // Assert
    expect(recorder.values, [1, 3, null, 4]);
  });

  test('watch of a key absent from the start reads null', () {
    // Arrange
    final prices = ObservableMap<String, int>();

    // Act
    final missing = prices.watch('eur');

    // Assert
    expect(missing.value, isNull);
  });

  test('a map of 100 000 entries changes in time', () {
    // Arrange
    final prices = ObservableMap<int, int>({for (var key = 0; key < 100000; key++) key: key});
    final watch = Stopwatch()..start();

    // Act
    for (var round = 0; round < 10; round++) {
      prices[round] = -round;
    }
    watch.stop();

    // Assert
    expect(prices[9], -9);
    expect(watch.elapsed, lessThan(const Duration(seconds: 3)));
  });
}
