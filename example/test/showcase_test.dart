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

import 'package:observable_example/observable_example.dart';
import 'package:test/test.dart';

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late Showcase showcase;

  setUp(() => showcase = Showcase());

  tearDown(() => showcase.close());

  test('a value changes through its methods and stays in its bounds', () {
    showcase.count.increment(4);

    showcase
      ..count.increment(20)
      ..size.next()
      ..log.mutate((log) => log.write('done'));

    expect(showcase.count.value, 10);
    expect(showcase.size.value, Size.large);
    expect(showcase.log.value.toString(), 'done');
  });

  test('a value that may be missing stays null until one is set', () {
    showcase.rating.increment();

    final before = showcase.rating.value;
    showcase
      ..rating.value = 9
      ..selected.value = 'first';

    expect(before, isNull);
    expect(showcase.rating.value, 5);
    expect(showcase.selected.valueOr('none'), 'first');
  });

  test('each value that may be missing ignores its methods while null', () {
    final isAcceptedBefore = showcase.isAccepted.value;

    showcase
      ..isAccepted.toggle()
      ..temperature.value = 80
      ..discount.value = -3
      ..pickedSize.next()
      ..lastSync.mutate((_) {});

    expect(isAcceptedBefore, isNull);
    expect(showcase.isAccepted.isNull, isTrue);
    expect(showcase.temperature.value, 60);
    expect(showcase.discount.value, 0);
    expect(showcase.pickedSize.isSet, isFalse);
    expect(showcase.lastSync.valueOr(DateTime.utc(2026)), DateTime.utc(2026));
  });

  test('a value that may be missing can be cleared back to null', () {
    showcase
      ..isAccepted.set(true)
      ..pickedSize.value = Size.large
      ..lastSync.value = DateTime.utc(2026, 12, 8);

    showcase
      ..isAccepted.clear()
      ..pickedSize.clear()
      ..lastSync.clear();

    expect(showcase.isAccepted.value, isNull);
    expect(showcase.pickedSize.value, isNull);
    expect(showcase.lastSync.value, isNull);
  });

  test('a collection emits a new value at each change', () async {
    final emitted = <List<String>>[];
    showcase.items.stream.listen(emitted.add);
    await _settle();

    showcase.items
      ..add('first')
      ..add('second');
    await _settle();

    expect(emitted, [
      <String>[],
      ['first'],
      ['first', 'second'],
    ]);
  });

  test('the derived value follows its source', () async {
    final before = showcase.greeting.value;

    showcase.name.append('Ana');
    await _settle();

    expect(before, 'Hello');
    expect(showcase.greeting.value, 'Hello, Ana');
  });

  test('the combined value follows each of its sources', () async {
    final before = showcase.summary.value;

    showcase
      ..count.increment()
      ..size.previous()
      ..items.add('first');
    await _settle();

    expect(before, 'count: 0, size: medium, items: 0');
    expect(showcase.summary.value, 'count: 1, size: small, items: 1');
  });
}
