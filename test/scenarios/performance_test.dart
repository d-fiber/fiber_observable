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

import 'dart:async';

import 'package:fiber_observable/fiber_observable.dart';
import 'package:test/test.dart';

import '../support/recorder.dart';

enum _Step { one, two, three }

void main() {
  test('100 000 changes reach a listener in time', () async {
    // Arrange
    final count = ObservableInt(value: 0);
    var received = 0;
    count.stream.listen((_) => received++);
    final stopwatch = Stopwatch()..start();

    // Act
    for (var step = 0; step < 100000; step++) {
      count.increment();
    }
    await Recorder.flush();
    stopwatch.stop();

    // Assert
    expect(received, 100001);
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 5)));
  });

  test('10 000 subscribers each get every change in time', () async {
    // Arrange
    final count = ObservableInt(value: 0);
    var received = 0;
    final subscriptions = [for (var index = 0; index < 10000; index++) count.stream.listen((_) => received++)];
    final stopwatch = Stopwatch()..start();

    // Act
    for (var step = 0; step < 10; step++) {
      count.increment();
    }
    await Recorder.flush();
    stopwatch.stop();
    await Future.wait(subscriptions.map((subscription) => subscription.cancel()));

    // Assert
    expect(received, 10000 * 11);
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 5)));
  });

  test('a combination of 1000 sources follows 100 changes in time', () async {
    // Arrange
    final sources = [for (var index = 0; index < 1000; index++) ObservableInt(value: 0)];
    final stopwatch = Stopwatch()..start();
    final sum = Combined.ofList(
      sources: sources,
      combine: (values) => values.fold<int>(0, (sum, value) => sum + value),
    );

    // Act
    for (var index = 0; index < 100; index++) {
      sources[index * 10].increment();
    }
    await Recorder.flush();
    stopwatch.stop();

    // Assert
    expect(sum.value, 100);
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 5)));
  });

  test('10 000 values derived from one source follow it in time', () async {
    // Arrange
    final count = ObservableInt(value: 0);
    final derived = [for (var index = 0; index < 10000; index++) count.map((count) => count + index)];
    final stopwatch = Stopwatch()..start();

    // Act
    count.increment();
    await Recorder.flush();
    stopwatch.stop();
    await Future.wait(derived.map((value) => value.close()));

    // Assert
    expect(derived.last.value, 10000);
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 5)));
  });

  test('10 000 items added one by one stay in time', () {
    // Arrange
    final items = ObservableList<int>();
    final stopwatch = Stopwatch()..start();

    // Act
    for (var index = 0; index < 10000; index++) {
      items.add(index);
    }
    stopwatch.stop();

    // Assert
    expect(items.length, 10000);
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 5)));
  });

  test('100 000 moves through an enum stay in time', () {
    // Arrange
    final step = ObservableEnum(value: _Step.one, values: _Step.values);
    final stopwatch = Stopwatch()..start();

    // Act
    for (var move = 0; move < 100000; move++) {
      step.next();
    }
    stopwatch.stop();

    // Assert
    expect(step.value, _Step.two);
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 5)));
  });
}
