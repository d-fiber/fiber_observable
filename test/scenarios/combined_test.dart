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

void main() {
  test('of2 to of9 follow a change of each of their sources', () async {
    // Arrange
    final s = [for (var index = 0; index < 9; index++) ObservableInt(value: index)];
    final sums = <ObservableDerived<int>>[
      Combined.of2(a: s[0], b: s[1], combine: (a, b) => a + b),
      Combined.of3(a: s[0], b: s[1], c: s[2], combine: (a, b, c) => a + b + c),
      Combined.of4(a: s[0], b: s[1], c: s[2], d: s[3], combine: (a, b, c, d) => a + b + c + d),
      Combined.of5(a: s[0], b: s[1], c: s[2], d: s[3], e: s[4], combine: (a, b, c, d, e) => a + b + c + d + e),
      Combined.of6(
        a: s[0],
        b: s[1],
        c: s[2],
        d: s[3],
        e: s[4],
        f: s[5],
        combine: (a, b, c, d, e, f) => a + b + c + d + e + f,
      ),
      Combined.of7(
        a: s[0],
        b: s[1],
        c: s[2],
        d: s[3],
        e: s[4],
        f: s[5],
        g: s[6],
        combine: (a, b, c, d, e, f, g) => a + b + c + d + e + f + g,
      ),
      Combined.of8(
        a: s[0],
        b: s[1],
        c: s[2],
        d: s[3],
        e: s[4],
        f: s[5],
        g: s[6],
        h: s[7],
        combine: (a, b, c, d, e, f, g, h) => a + b + c + d + e + f + g + h,
      ),
      Combined.of9(
        a: s[0],
        b: s[1],
        c: s[2],
        d: s[3],
        e: s[4],
        f: s[5],
        g: s[6],
        h: s[7],
        i: s[8],
        combine: (a, b, c, d, e, f, g, h, i) => a + b + c + d + e + f + g + h + i,
      ),
    ];

    // Act
    for (final source in s) {
      source.increment(100);
    }
    await Recorder.flush();

    // Assert
    for (var index = 0; index < sums.length; index++) {
      final count = index + 2;
      final expected = [for (var i = 0; i < count; i++) s[i].value].reduce((a, b) => a + b);
      expect(sums[index].value, expected);
    }
  });

  test('a combination of a stream that does not replay follows the others', () async {
    // Arrange
    final controller = StreamController<int>.broadcast();
    addTearDown(controller.close);
    final fixed = Observable(value: 1, stream: controller.stream);
    final count = ObservableInt(value: 10);
    final total = Combined.of2(a: count, b: fixed, combine: (a, b) => a + b);

    // Act
    count.value = 20;
    await Recorder.flush();
    final afterCount = total.value;
    controller.add(5);
    await Recorder.flush();

    // Assert
    expect(afterCount, 21);
    expect(total.value, 25);
  });

  test('a combination making a new object emits no copy of the first', () async {
    // Arrange
    final a = ObservableInt(value: 1);
    final b = ObservableInt(value: 2);
    final pair = Combined.of2(a: a, b: b, combine: (a, b) => [a, b]);
    final listed = Combined.ofList(sources: [a, b], combine: (values) => [...values]);
    final pairs = Recorder(pair.stream);
    final lists = Recorder(listed.stream);

    // Act
    await Recorder.flush();

    // Assert
    expect(pairs.values, hasLength(1));
    expect(lists.values, hasLength(1));
  });

  test('ofList calls combine once at creation', () async {
    // Arrange
    final sources = [ObservableInt(value: 1), ObservableInt(value: 2)];
    var calls = 0;

    // Act
    Combined.ofList(
      sources: sources,
      combine: (values) {
        calls++;
        return values.length;
      },
    );
    await Recorder.flush();

    // Assert
    expect(calls, 1);
  });

  test('two sources changed in one go show a mixed value first', () async {
    // Arrange
    final first = ObservableInt(value: 1);
    final second = ObservableInt(value: 1);
    final both = Combined.of2(a: first, b: second, combine: (a, b) => '$a$b');
    final recorder = Recorder(both.stream);

    // Act
    first.value = 2;
    second.value = 2;
    await Recorder.flush();

    // Assert
    expect(recorder.values, ['11', '21', '22']);
  });

  test('the same observable given twice is followed once per change', () async {
    // Arrange
    final count = ObservableInt(value: 1);
    final square = Combined.of2(a: count, b: count, combine: (a, b) => a * b);
    final recorder = Recorder(square.stream);

    // Act
    count.value = 3;
    await Recorder.flush();

    // Assert
    expect(recorder.values, [1, 3, 9]);
  });

  test('a combination keeps following after one source closes', () async {
    // Arrange
    final a = ObservableInt(value: 1);
    final b = ObservableInt(value: 2);
    final sum = Combined.of2(a: a, b: b, combine: (a, b) => a + b);

    // Act
    await a.close();
    b.value = 10;
    await Recorder.flush();

    // Assert
    expect(sum.value, 11);
    expect(sum.isClosed, isFalse);
  });

  test('a combination closes once every source has closed', () async {
    // Arrange
    final a = ObservableInt(value: 1);
    final b = ObservableInt(value: 2);
    final sum = Combined.of2(a: a, b: b, combine: (a, b) => a + b);

    // Act
    await Future.wait([a.close(), b.close()]);
    await Recorder.flush();

    // Assert
    expect(sum.isClosed, isTrue);
  });

  test('ofList of no source holds what combine makes of none, closed', () async {
    // Arrange
    final sources = <Observable<int>>[];

    // Act
    final count = Combined.ofList(sources: sources, combine: (values) => values.length);
    await Recorder.flush();

    // Assert
    expect(count.value, 0);
    expect(count.isClosed, isTrue);
  });

  test('ofList of one source follows it', () async {
    // Arrange
    final only = ObservableInt(value: 1);
    final doubled = Combined.ofList(sources: [only], combine: (values) => values.single * 2);

    // Act
    only.value = 4;
    await Recorder.flush();

    // Assert
    expect(doubled.value, 8);
  });

  test('closing a combination stops listening to every source', () async {
    // Arrange
    final first = StreamController<int>.broadcast();
    addTearDown(first.close);
    final second = StreamController<int>.broadcast();
    addTearDown(second.close);
    final sum = Combined.of2(
      a: Observable(value: 1, stream: first.stream),
      b: Observable(value: 2, stream: second.stream),
      combine: (a, b) => a + b,
    );
    final isBothListened = first.hasListener && second.hasListener;

    // Act
    await sum.close();

    // Assert
    expect(isBothListened, isTrue);
    expect(first.hasListener || second.hasListener, isFalse);
  });

  test('a combine that throws later reaches the zone and goes on', () async {
    // Arrange
    final errors = <Object>[];
    final a = ObservableInt(value: 1);
    final b = ObservableInt(value: 1);
    late final ObservableDerived<int> ratio;

    // Act
    await runZonedGuarded(() async {
      ratio = Combined.of2(a: a, b: b, combine: (a, b) => a ~/ b);
      b.value = 0;
      await Recorder.flush();
      b.value = 2;
      a.value = 8;
      await Recorder.flush();
    }, (error, stack) => errors.add(error));

    // Assert
    expect(errors, hasLength(1));
    expect(ratio.value, 4);
  });

  test('a combination of combinations settles on the right value', () async {
    // Arrange
    final a = ObservableInt(value: 1);
    final b = ObservableInt(value: 2);
    final c = ObservableInt(value: 3);
    final ab = Combined.of2(a: a, b: b, combine: (a, b) => a + b);
    final abc = Combined.of2(a: ab, b: c, combine: (a, b) => a * b);

    // Act
    a.value = 5;
    c.value = 10;
    await Recorder.flush();

    // Assert
    expect(abc.value, 70);
  });
}
