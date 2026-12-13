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

import '../../support/recorder.dart';

void main() {
  test('a derived value is read-only', () {
    // Arrange
    final count = ObservableInt(value: 1);

    // Act
    final doubled = count.map((count) => count * 2);

    // Assert
    expect(doubled, isA<Observable<int>>());
    expect(doubled, isNot(isA<MutableObservable<int>>()));
  });

  test('a derived value follows its sources, once per change', () async {
    // Arrange
    final count = ObservableInt(value: 1);
    final isBig = count.map((count) => count > 10);
    final recorder = Recorder(isBig.stream);

    // Act
    count.value = 2;
    await Recorder.flush();
    count.value = 20;
    await Recorder.flush();

    // Assert
    expect(recorder.values, [false, true]);
    expect(isBig.value, isTrue);
  });

  test('close stops it and ends its stream', () async {
    // Arrange
    final count = ObservableInt(value: 1);
    final doubled = count.map((count) => count * 2);
    final recorder = Recorder(doubled.stream);

    // Act
    await doubled.close();
    count.value = 5;
    await Recorder.flush();

    // Assert
    expect(doubled.isClosed, isTrue);
    expect(recorder.isDone, isTrue);
    expect(doubled.value, 2);
  });

  test('it closes when its sources end', () async {
    // Arrange
    final count = ObservableInt(value: 1);
    final doubled = count.map((count) => count * 2);

    // Act
    await count.close();
    await Recorder.flush();

    // Assert
    expect(doubled.isClosed, isTrue);
  });

  test('fromStream follows a stream and closes with it', () async {
    // Arrange
    final controller = StreamController<int>();
    final position = ObservableDerived.fromStream(source: controller.stream, initial: 0);

    // Act
    controller.add(3);
    await controller.close();
    await Recorder.flush();

    // Assert
    expect(position.value, 3);
    expect(position.isClosed, isTrue);
  });

  test('fromStream with distinct false emits each value', () async {
    // Arrange
    final controller = StreamController<int>();
    addTearDown(controller.close);
    final taps = ObservableDerived.fromStream(source: controller.stream, initial: 0, isDistinct: false);
    final recorder = Recorder(taps.stream);

    // Act
    controller
      ..add(0)
      ..add(0);
    await Recorder.flush();

    // Assert
    expect(recorder.values, [0, 0, 0]);
  });
}
