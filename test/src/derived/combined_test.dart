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
  test('of2 makes a value of two observables, now and after', () async {
    // Arrange
    final price = ObservableInt(value: 10);
    final quantity = ObservableInt(value: 2);
    final total = Combined.of2(a: price, b: quantity, combine: (a, b) => a * b);
    final recorder = Recorder(total.stream);

    // Act
    await Recorder.flush();
    quantity.increment();
    await Recorder.flush();

    // Assert
    expect(recorder.values, [20, 30]);
  });

  test('of3 follows a change of any of its sources', () async {
    // Arrange
    final cart = ObservableList<String>(['book']);
    final isOnline = ObservableBoolean(true);
    final isLoggedIn = ObservableBoolean();
    final isCheckoutAllowed = Combined.of3(
      a: cart,
      b: isOnline,
      c: isLoggedIn,
      combine: (a, b, c) => a.isNotEmpty && b && c,
    );

    // Act
    await Recorder.flush();
    isLoggedIn.set(true);
    await Recorder.flush();
    final isAllowedAfterLogin = isCheckoutAllowed.value;
    cart.clear();
    await Recorder.flush();

    // Assert
    expect(isAllowedAfterLogin, isTrue);
    expect(isCheckoutAllowed.value, isFalse);
  });

  test('a change that leaves the combined value as it was emits nothing', () async {
    // Arrange
    final a = ObservableInt(value: 1);
    final b = ObservableInt(value: 5);
    final isAnyBig = Combined.of2(a: a, b: b, combine: (a, b) => a > 3 || b > 3);
    final recorder = Recorder(isAnyBig.stream);

    // Act
    await Recorder.flush();
    a.value = 2;
    await Recorder.flush();

    // Assert
    expect(recorder.values, [true]);
  });

  test('of9 makes a value of nine observables', () async {
    // Arrange
    final values = [for (var index = 1; index <= 9; index++) ObservableInt(value: index)];
    final sum = Combined.of9(
      a: values[0],
      b: values[1],
      c: values[2],
      d: values[3],
      e: values[4],
      f: values[5],
      g: values[6],
      h: values[7],
      i: values[8],
      combine: (a, b, c, d, e, f, g, h, i) => a + b + c + d + e + f + g + h + i,
    );
    final initial = sum.value;

    // Act
    await Recorder.flush();
    values[8].value = 0;
    await Recorder.flush();

    // Assert
    expect(initial, 45);
    expect(sum.value, 36);
  });

  test('ofList makes a value of any number of observables', () async {
    // Arrange
    final steps = [ObservableBoolean(true), ObservableBoolean(), ObservableBoolean(true)];
    final isAllDone = Combined.ofList(sources: steps, combine: (states) => states.every((isDone) => isDone));
    final isInitial = isAllDone.value;

    // Act
    await Recorder.flush();
    steps[1].set(true);
    await Recorder.flush();

    // Assert
    expect(isInitial, isFalse);
    expect(isAllDone.value, isTrue);
  });

  test('a combination closes once every source has closed', () async {
    // Arrange
    final a = ObservableInt(value: 1);
    final b = ObservableInt(value: 2);
    final sum = Combined.of2(a: a, b: b, combine: (a, b) => a + b);
    await Recorder.flush();

    // Act
    await a.close();
    await b.close();
    await Recorder.flush();

    // Assert
    expect(sum.isClosed, isTrue);
  });
}
