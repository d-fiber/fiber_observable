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

import 'package:collection/collection.dart';
import 'package:fiber_observable/src/collections/observable_collection.dart';
import 'package:fiber_observable/src/core/same_value.dart';
import 'package:meta/meta.dart';

const ListEquality<Object?> _equality = ListEquality<Object?>(SameValueEquality());

/// A list changed item by item.
///
/// Use it for a list of jobs that screens show and follow.
///
/// ```dart
/// final jobs = ObservableList<Job>();
/// jobs.add(job);
/// jobs.updateWhere(test: (job) => job.id == id, change: (job) => job.done());
/// final urgent = jobs.where((job) => job.isUrgent);
/// ```
final class ObservableList<E> extends ObservableCollection<List<E>> {
  /// An observable list of [items], empty when none are given.
  ObservableList([Iterable<E> items = const []]) : super(List<E>.unmodifiable(items));

  /// A list of [initial], then of the items of each value of [source].
  ObservableList._following({required Stream<Iterable<E>> source, required Iterable<E> initial})
    : super(List<E>.unmodifiable(initial)) {
    follow<Iterable<E>>(source: source, onValue: (items) => value = List<E>.of(items));
  }

  @override
  int get length => value.length;

  /// The item at [index].
  E operator [](int index) => value[index];

  /// Replaces the item at [index] with [item].
  void operator []=(int index, E item) => modify((items) => items[index] = item);

  /// Whether an item is equal to [item].
  bool contains(E item) => value.contains(item);

  /// Adds [item] at the end.
  void add(E item) => modify((items) => items.add(item));

  /// Adds [items] at the end, in order.
  void addAll(Iterable<E> items) => modify((list) => list.addAll(items));

  /// Inserts [item] at [index], moving the items after it.
  void insert({required int index, required E item}) => modify((items) => items.insert(index, item));

  /// Inserts [items] at [index], in order.
  void insertAll({required int index, required Iterable<E> items}) => modify((list) => list.insertAll(index, items));

  /// Removes the first item equal to [item], and returns whether there was
  /// one.
  bool remove(E item) {
    final index = value.indexOf(item);
    if (index == -1) return false;
    removeAt(index);
    return true;
  }

  /// Removes the item at [index], and returns it.
  ///
  /// Throws a [RangeError] when [index] is out of the list.
  E removeAt(int index) {
    late E removed;
    modify((items) => removed = items.removeAt(index));
    return removed;
  }

  /// Removes every item [test] accepts.
  void removeWhere(bool Function(E item) test) => modify((items) => items.removeWhere(test));

  /// Keeps only the items [test] accepts.
  void retainWhere(bool Function(E item) test) => modify((items) => items.retainWhere(test));

  /// Removes every item.
  void clear() => value = const [];

  /// Replaces the item at [index] with what [change] makes of it.
  void updateAt({required int index, required E Function(E item) change}) =>
      modify((items) => items[index] = change(items[index]));

  /// Replaces each item [test] accepts with what [change] makes of it, and
  /// returns how many were changed.
  int updateWhere({required bool Function(E item) test, required E Function(E item) change}) {
    var count = 0;
    modify((items) {
      for (var index = 0; index < items.length; index++) {
        if (test(items[index])) {
          items[index] = change(items[index]);
          count++;
        }
      }
    });
    return count;
  }

  /// Removes [item] when it is there, adds it at the end when it is not,
  /// and returns whether it is there now, for a selection kept in order.
  bool toggle(E item) {
    if (remove(item)) return false;
    add(item);
    return true;
  }

  /// Moves the item at [from] to [to], as a list reordered by drag and
  /// drop does.
  ///
  /// [to] is the index of the item once moved, read in the list without it.
  void move({required int from, required int to}) => modify((items) => items.insert(to, items.removeAt(from)));

  /// Sorts the items by [compare], or by their natural order when it is
  /// `null`.
  void sort([int Function(E a, E b)? compare]) => modify((items) => items.sort(compare));

  /// The items [test] accepts, kept up to date with this list.
  ///
  /// ```dart
  /// final urgent = jobs.where((job) => job.isUrgent);
  /// ```
  ///
  /// It closes with this list.
  ObservableList<E> where(bool Function(E item) test) =>
      ObservableList._following(source: stream.skip(1).map((items) => items.where(test)), initial: value.where(test));

  /// What [convert] makes of each item, kept up to date with this list.
  ///
  /// ```dart
  /// final titles = jobs.mapItems((job) => job.title);
  /// ```
  ///
  /// It closes with this list.
  ObservableList<R> mapItems<R>(R Function(E item) convert) => ObservableList<R>._following(
    source: stream.skip(1).map((items) => items.map(convert)),
    initial: value.map(convert),
  );

  @protected
  @override
  List<E> modifiableCopyOf(List<E> items) => List<E>.of(items);

  @protected
  @override
  List<E> unmodifiableCopyOf(List<E> items) => List<E>.unmodifiable(items);

  @protected
  @override
  bool haveSameContents({required List<E> first, required List<E> second}) => _equality.equals(first, second);
}
