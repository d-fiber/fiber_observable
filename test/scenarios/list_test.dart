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

final class _Job {
  String title;

  _Job(this.title);
}

void main() {
  test('each mutating method emits exactly once per real change', () async {
    // Arrange
    final items = ObservableList<int>();
    final recorder = Recorder(items.stream);

    // Act
    items
      ..add(3)
      ..addAll([1, 2])
      ..insert(index: 0, item: 0)
      ..insertAll(index: 1, items: [9])
      ..remove(9)
      ..removeAt(0);
    items[0] = 4;
    items
      ..updateAt(index: 0, change: (item) => item + 1)
      ..updateWhere(test: (item) => item == 1, change: (item) => 6)
      ..removeWhere((item) => item == 6)
      ..retainWhere((item) => item > 0)
      ..toggle(7)
      ..move(from: 0, to: 2)
      ..sort()
      ..modify((items) => items.add(8))
      ..clear();
    await Recorder.flush();

    // Assert
    expect(recorder.values, [
      <int>[],
      [3],
      [3, 1, 2],
      [0, 3, 1, 2],
      [0, 9, 3, 1, 2],
      [0, 3, 1, 2],
      [3, 1, 2],
      [4, 1, 2],
      [5, 1, 2],
      [5, 6, 2],
      [5, 2],
      [5, 2, 7],
      [2, 7, 5],
      [2, 5, 7],
      [2, 5, 7, 8],
      <int>[],
    ]);
  });

  test('operations that change nothing emit nothing', () async {
    // Arrange
    final items = ObservableList<int>([1, 2, 3]);
    final recorder = Recorder(items.stream);

    // Act
    items
      ..addAll(const [])
      ..insertAll(index: 1, items: const [])
      ..remove(42)
      ..removeWhere((item) => item > 10)
      ..retainWhere((item) => item < 10)
      ..updateWhere(test: (item) => item > 10, change: (item) => 0)
      ..updateAt(index: 0, change: (item) => item)
      ..move(from: 1, to: 1)
      ..sort()
      ..modify((items) {})
      ..value = [1, 2, 3];
    items[2] = 3;
    await Recorder.flush();

    // Assert
    expect(recorder.values, [
      [1, 2, 3],
    ]);
  });

  test('clear on an empty list emits nothing', () async {
    // Arrange
    final items = ObservableList<int>();
    final recorder = Recorder(items.stream);

    // Act
    items
      ..clear()
      ..reset();
    await Recorder.flush();

    // Assert
    expect(recorder.values, [<int>[]]);
  });

  test('a value handed to a listener cannot change the list', () async {
    // Arrange
    final items = ObservableList<int>([1]);
    final recorder = Recorder(items.stream);

    // Act
    await Recorder.flush();

    // Assert
    expect(() => recorder.values.single.add(99), throwsUnsupportedError);
    expect(items.value, [1]);
  });

  test('the list given at creation or set is copied', () {
    // Arrange
    final given = [1, 2];
    final items = ObservableList<int>(given);
    final next = [3];

    // Act
    items.value = next;
    given.add(9);
    next.add(9);

    // Assert
    expect(items.value, [3]);
    expect(items.initial, [1, 2]);
  });

  test('the copy given to modify cannot be kept to change the list later', () {
    // Arrange
    final items = ObservableList<int>([1]);
    final kept = <List<int>>[];

    // Act
    items.modify(kept.add);
    kept.single.add(2);

    // Assert
    expect(items.value, [1]);
  });

  test('a modify that throws changes nothing and emits nothing', () async {
    // Arrange
    final items = ObservableList<int>([1, 2]);
    final recorder = Recorder(items.stream);

    // Act
    void act() => items.modify((items) {
      items.clear();
      throw const FormatException('halfway');
    });

    // Assert
    expect(act, throwsFormatException);
    await Recorder.flush();
    expect(items.value, [1, 2]);
    expect(recorder.values, hasLength(1));
  });

  test('a removeWhere test that throws changes nothing', () {
    // Arrange
    final items = ObservableList<int>([1, 2, 3]);

    // Act
    void act() => items.removeWhere((item) => item == 2 ? throw StateError('test') : item == 1);

    // Assert
    expect(act, throwsStateError);
    expect(items.value, [1, 2, 3]);
  });

  test('a change nested in modify is refused instead of lost', () {
    // Arrange
    final items = ObservableList<int>([0]);

    // Act
    void act() => items.modify((list) {
      items.add(1);
      list.add(2);
    });

    // Assert
    expect(act, throwsA(isA<ObservableReentrantChangeError>()));
    expect(items.value, [0]);
  });

  test('a change nested in the test of removeWhere is refused', () {
    // Arrange
    final items = ObservableList<int>([1, 2]);

    // Act
    void act() => items.removeWhere((item) {
      items.add(3);
      return item == 1;
    });

    // Assert
    expect(act, throwsA(isA<ObservableReentrantChangeError>()));
    expect(items.value, [1, 2]);
  });

  test('a change nested in updateWhere is refused', () {
    // Arrange
    final items = ObservableList<int>([1, 2]);

    // Act
    void act() => items.updateWhere(
      test: (item) => true,
      change: (item) {
        items.clear();
        return item;
      },
    );

    // Assert
    expect(act, throwsA(isA<ObservableReentrantChangeError>()));
    expect(items.value, [1, 2]);
  });

  test('the list stays usable after a refused nested change', () {
    // Arrange
    final items = ObservableList<int>([1]);
    expect(() => items.modify((list) => items.add(2)), throwsA(isA<ObservableReentrantChangeError>()));

    // Act
    items
      ..add(3)
      ..add(4);

    // Assert
    expect(items.value, [1, 3, 4]);
  });

  test('out of range indexes throw a RangeError and change nothing', () {
    // Arrange
    final items = ObservableList<int>([1]);

    // Act
    final actions = <void Function()>[
      () => items.removeAt(5),
      () => items.insert(index: -1, item: 0),
      () => items[3] = 0,
      () => items.updateAt(index: 1, change: (item) => item),
      () => items.move(from: 0, to: 4),
    ];

    // Assert
    for (final action in actions) {
      expect(action, throwsRangeError);
    }
    expect(items.value, [1]);
  });

  test('move reads the target index in the list without the item', () {
    // Arrange
    final items = ObservableList<String>(['a', 'b', 'c', 'd']);

    // Act
    items.move(from: 0, to: 3);
    final toEnd = [...items.value];
    items.move(from: 3, to: 0);

    // Assert
    expect(toEnd, ['b', 'c', 'd', 'a']);
    expect(items.value, ['a', 'b', 'c', 'd']);
  });

  test('remove and toggle act on the first equal item only', () {
    // Arrange
    final items = ObservableList<int>([1, 2, 1]);

    // Act
    items.remove(1);
    final afterRemove = [...items.value];
    final isThere = items.toggle(1);

    // Assert
    expect(afterRemove, [2, 1]);
    expect(isThere, isFalse);
    expect(items.value, [2]);
  });

  test('updateWhere counts the items accepted, changed or not', () {
    // Arrange
    final items = ObservableList<int>([1, 1, 2]);

    // Act
    final count = items.updateWhere(test: (item) => item == 1, change: (item) => item);

    // Assert
    expect(count, 2);
  });

  test('items changed in place are not seen, as they stay equal', () async {
    // Arrange
    final job = _Job('draft');
    final jobs = ObservableList<_Job>([job]);
    final recorder = Recorder(jobs.stream);

    // Act
    jobs.modify((jobs) => jobs.first.title = 'done');
    jobs.updateAt(index: 0, change: (job) => job);
    await Recorder.flush();

    // Assert
    expect(recorder.values, hasLength(1));
    expect(jobs.value.first.title, 'done');
  });

  test('nested lists are not copied deeply', () {
    // Arrange
    final inner = [1];
    final rows = ObservableList<List<int>>([inner]);

    // Act
    inner.add(2);

    // Assert
    expect(rows.value.first, [1, 2]);
  });

  test('a listener that changes the list sees each step in order', () async {
    // Arrange
    final items = ObservableList<int>();
    final recorder = Recorder(items.stream);
    items.stream.listen((list) {
      if (list.length < 3) {
        items.add(list.length);
      }
    });

    // Act
    await Recorder.flush();

    // Assert
    expect(recorder.values, [
      <int>[],
      [0],
      [0, 1],
      [0, 1, 2],
    ]);
  });

  test('a list of 100 000 items changes and compares in time', () {
    // Arrange
    final items = ObservableList<int>(List<int>.generate(100000, (i) => i));
    final watch = Stopwatch()..start();

    // Act
    items
      ..add(-1)
      ..sort()
      ..value = [...items.value]
      ..removeWhere((item) => item.isOdd);
    watch.stop();

    // Assert
    expect(items.length, 50000);
    expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
  });

  test('where emits only when the accepted items change', () async {
    // Arrange
    final items = ObservableList<int>([1, 2]);
    final evens = items.where((item) => item.isEven);
    final recorder = Recorder(evens.stream);

    // Act
    items
      ..add(3)
      ..add(4)
      ..remove(1);
    await Recorder.flush();

    // Assert
    expect(recorder.values, [
      [2],
      [2, 4],
    ]);
  });

  test('a where made before a change catches that change', () async {
    // Arrange
    final items = ObservableList<int>([2]);

    // Act
    final evens = items.where((item) => item.isEven);
    items.add(4);
    await Recorder.flush();

    // Assert
    expect(evens.value, [2, 4]);
  });
}
