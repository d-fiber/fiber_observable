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
  test('a map changes key by key', () {
    // Arrange
    final prices = ObservableMap<String, int>({'eur': 10});

    // Act
    prices['usd'] = 12;
    prices
      ..update(key: 'eur', change: (price) => price + 1)
      ..update(key: 'gbp', change: (price) => price, ifAbsent: () => 9)
      ..addAll({'chf': 11});
    final removed = prices.remove('chf');
    final kept = prices.putIfAbsent(key: 'eur', ifAbsent: () => 0);

    // Assert
    expect(prices.value, {'eur': 11, 'usd': 12, 'gbp': 9});
    expect(removed, 11);
    expect(kept, 11);
    expect(prices['usd'], 12);
    expect(() => prices.value['x'] = 1, throwsUnsupportedError);
  });

  test('watch follows one key and skips the changes of the others', () async {
    // Arrange
    final prices = ObservableMap<String, int>({'eur': 10});
    final euro = prices.watch('eur');
    final recorder = Recorder(euro.stream);

    // Act
    prices['usd'] = 12;
    await Recorder.flush();
    prices['eur'] = 11;
    await Recorder.flush();

    // Assert
    expect(recorder.values, [10, 11]);
  });

  test('a map change that leaves the entries as they were emits nothing', () async {
    // Arrange
    final prices = ObservableMap<String, int>({'eur': 10});
    final recorder = Recorder(prices.stream);

    // Act
    prices['eur'] = 10;
    prices.removeWhere((key, price) => price > 100);
    await Recorder.flush();

    // Assert
    expect(recorder.values, hasLength(1));
  });

  test('reset gives back the first entries', () {
    // Arrange
    final prices = ObservableMap<String, int>({'eur': 1});
    prices['usd'] = 2;

    // Act
    prices.reset();

    // Assert
    expect(prices.value, {'eur': 1});
  });

  test('a map holding NaN set again to the same entries emits nothing', () async {
    // Arrange
    final rates = ObservableMap<String, double>({'eur': double.nan});
    final recorder = Recorder(rates.stream);
    await Recorder.flush();

    // Act
    rates.value = {'eur': double.nan};
    await Recorder.flush();

    // Assert
    expect(recorder.values, hasLength(1));
  });
}
