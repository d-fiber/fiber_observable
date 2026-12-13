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

import 'package:fake_async/fake_async.dart';
import 'package:fiber_observable/fiber_observable.dart';
import 'package:rxdart/rxdart.dart';
import 'package:test/test.dart';

void main() {
  test('derived values settle on the microtasks, with no time passing', () {
    fakeAsync((async) {
      // Arrange
      final count = ObservableInt(value: 1);
      final doubled = count.map((count) => count * 2);
      final total = Combined.of2(a: count, b: doubled, combine: (a, b) => a + b);

      // Act
      count.value = 2;
      async.flushMicrotasks();

      // Assert
      expect(doubled.value, 4);
      expect(total.value, 6);
      expect(async.elapsed, Duration.zero);
    });
  });

  test('a debounced search follows the text once typing stops', () {
    fakeAsync((async) {
      // Arrange
      final query = ObservableString();
      final search = ObservableDerived.fromStream(
        source: query.stream.debounceTime(const Duration(milliseconds: 300)),
        initial: '',
      );

      // Act
      query.append('p');
      async.elapse(const Duration(milliseconds: 100));
      query.append('a');
      async.elapse(const Duration(milliseconds: 100));
      final whileTyping = search.value;
      async.elapse(const Duration(milliseconds: 300));

      // Assert
      expect(whileTyping, '');
      expect(search.value, 'pa');
    });
  });

  test('a value changed by a timer reaches its derived values', () {
    fakeAsync((async) {
      // Arrange
      final seconds = ObservableInt(value: 0);
      final label = seconds.map((seconds) => '${seconds}s');
      final ticks = Stream<int>.periodic(const Duration(seconds: 1), (tick) => tick + 1).take(3);
      ticks.listen((tick) => seconds.value = tick);

      // Act
      async.elapse(const Duration(seconds: 5));

      // Assert
      expect(label.value, '3s');
    });
  });
}
