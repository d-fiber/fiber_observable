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
  test('map follows the part it picks, each change emitted once', () async {
    // Arrange
    final count = ObservableInt(value: 1);
    final isBig = count.map((value) => value > 10);
    final recorder = Recorder(isBig.stream);

    // Act
    count.value = 2;
    await Recorder.flush();
    count.value = 20;
    await Recorder.flush();

    // Assert
    expect(recorder.values, [false, true]);
  });

  test('combineWith follows two observables', () async {
    // Arrange
    final isOnline = ObservableBoolean(true);
    final isLoggedIn = ObservableBoolean();
    final isSyncAllowed = isOnline.combineWith(other: isLoggedIn, combine: (value, other) => value && other);
    final recorder = Recorder(isSyncAllowed.stream);

    // Act
    await Recorder.flush();
    isLoggedIn.value = true;
    await Recorder.flush();

    // Assert
    expect(recorder.values, [false, true]);
    expect(isSyncAllowed.value, isTrue);
  });

  test('a typed value derives like any observable', () async {
    // Arrange
    final query = ObservableString();
    final isQueried = query.map((text) => text.isNotEmpty);

    // Act
    query.append('a');
    await Recorder.flush();

    // Assert
    expect(isQueried.value, isTrue);
  });
}
