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
  test('each change emits a new unmodifiable list', () async {
    // Arrange
    final items = ObservableList<int>([1]);
    final first = items.value;
    final recorder = Recorder(items.stream);

    // Act
    items.add(2);
    await Recorder.flush();

    // Assert
    expect(recorder.values, [
      [1],
      [1, 2],
    ]);
    expect(identical(items.value, first), isFalse);
    expect(() => items.value.add(3), throwsUnsupportedError);
  });

  test('add, insert and remove change the items', () {
    // Arrange
    final items = ObservableList<String>(['b']);

    // Act
    items
      ..add('d')
      ..insert(index: 0, item: 'a')
      ..insertAll(index: 2, items: ['c'])
      ..addAll(['e', 'f'])
      ..remove('f');
    final removed = items.removeAt(4);

    // Assert
    expect(items.value, ['a', 'b', 'c', 'd']);
    expect(removed, 'e');
  });

  test('a change that leaves the items as they were emits nothing', () async {
    // Arrange
    final items = ObservableList<int>([1, 2]);
    final recorder = Recorder(items.stream);

    // Act
    final isRemoved = items.remove(9);
    items
      ..removeWhere((item) => item > 5)
      ..addAll(const [])
      ..sort()
      ..value = [1, 2];
    await Recorder.flush();

    // Assert
    expect(isRemoved, isFalse);
    expect(recorder.values, [
      [1, 2],
    ]);
  });

  test('removeWhere, retainWhere and clear drop items', () {
    // Arrange
    final items = ObservableList<int>([1, 2, 3, 4, 5]);

    // Act
    items
      ..removeWhere((item) => item == 1)
      ..retainWhere((item) => item.isEven);
    final kept = items.value;
    items.clear();

    // Assert
    expect(kept, [2, 4]);
    expect(items.isEmpty, isTrue);
  });

  test('updateAt, updateWhere and the index operator replace items', () {
    // Arrange
    final items = ObservableList<int>([1, 2, 3]);

    // Act
    items[0] = 10;
    items.updateAt(index: 1, change: (item) => item * 10);
    final updated = items.updateWhere(test: (item) => item < 10, change: (item) => 0);

    // Assert
    expect(items.value, [10, 20, 0]);
    expect(updated, 1);
    expect(items[1], 20);
  });

  test('toggle adds an item that is missing and removes one that is there', () {
    // Arrange
    final selection = ObservableList<String>(['a']);

    // Act
    final isBAdded = selection.toggle('b');
    final isAAdded = selection.toggle('a');

    // Assert
    expect(isBAdded, isTrue);
    expect(isAAdded, isFalse);
    expect(selection.value, ['b']);
  });

  test('move and sort reorder the items', () {
    // Arrange
    final items = ObservableList<int>([3, 1, 2]);

    // Act
    items.move(from: 0, to: 2);
    final moved = items.value;
    items.sort((a, b) => b.compareTo(a));

    // Assert
    expect(moved, [1, 2, 3]);
    expect(items.value, [3, 2, 1]);
  });

  test('modify emits several changes once', () async {
    // Arrange
    final items = ObservableList<int>([3, 1, 2]);
    final recorder = Recorder(items.stream);

    // Act
    items.modify(
      (list) => list
        ..removeWhere((item) => item == 2)
        ..sort(),
    );
    await Recorder.flush();

    // Assert
    expect(recorder.values, [
      [3, 1, 2],
      [1, 3],
    ]);
  });

  test('where follows the items it accepts and skips other changes', () async {
    // Arrange
    final items = ObservableList<int>([1, 2]);
    final even = items.where((item) => item.isEven);
    final recorder = Recorder(even.stream);

    // Act
    items.add(3);
    await Recorder.flush();
    items.add(4);
    await Recorder.flush();

    // Assert
    expect(recorder.values, [
      [2],
      [2, 4],
    ]);
  });

  test('mapItems follows what it makes of each item', () async {
    // Arrange
    final items = ObservableList<int>([1]);
    final labels = items.mapItems((item) => '#$item');

    // Act
    items.add(2);
    await Recorder.flush();

    // Assert
    expect(labels.value, ['#1', '#2']);
  });

  test('a derived list closes with its source', () async {
    // Arrange
    final items = ObservableList<int>([1]);
    final even = items.where((item) => item.isEven);
    await Recorder.flush();

    // Act
    await items.close();
    await Recorder.flush();

    // Assert
    expect(even.isClosed, isTrue);
  });

  test('reset gives back the first items', () {
    // Arrange
    final items = ObservableList<int>([1])..add(2);

    // Act
    items.reset();

    // Assert
    expect(items.value, [1]);
  });

  test('a list holding NaN set again to the same items emits nothing', () async {
    // Arrange
    final samples = ObservableList<double>([1, double.nan]);
    final recorder = Recorder(samples.stream);
    await Recorder.flush();

    // Act
    samples.value = [1, double.nan];
    await Recorder.flush();

    // Assert
    expect(recorder.values, hasLength(1));
  });
}
