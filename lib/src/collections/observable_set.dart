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

const SetEquality<Object?> _equality = SetEquality<Object?>(SameValueEquality());

/// A set changed item by item.
///
/// Use it for the ids selected in a list that screens show and follow.
///
/// ```dart
/// final selection = ObservableSet<String>();
/// selection.toggle(job.id);
/// final count = selection.map((ids) => ids.length);
/// ```
final class ObservableSet<E> extends ObservableCollection<Set<E>> {
  /// An observable set of [items], empty when none are given.
  ObservableSet([Iterable<E> items = const []]) : super(Set<E>.unmodifiable(items));

  @override
  int get length => value.length;

  /// Whether [item] is in the set.
  bool contains(E item) => value.contains(item);

  /// Adds [item], and returns whether it was missing.
  bool add(E item) {
    if (contains(item)) return false;
    modify((items) => items.add(item));
    return true;
  }

  /// Adds every item of [items].
  void addAll(Iterable<E> items) => modify((set) => set.addAll(items));

  /// Removes [item], and returns whether it was there.
  bool remove(E item) {
    if (!contains(item)) return false;
    modify((items) => items.remove(item));
    return true;
  }

  /// Removes every item of [items].
  void removeAll(Iterable<E> items) => modify((set) => set.removeAll(items));

  /// Removes every item [test] accepts.
  void removeWhere(bool Function(E item) test) => modify((items) => items.removeWhere(test));

  /// Removes [item] when it is there, adds it when it is not, and returns
  /// whether it is there now.
  bool toggle(E item) {
    if (remove(item)) return false;
    return add(item);
  }

  /// Removes every item.
  void clear() => value = const {};

  @protected
  @override
  Set<E> modifiableCopyOf(Set<E> items) => Set<E>.of(items);

  @protected
  @override
  Set<E> unmodifiableCopyOf(Set<E> items) => Set<E>.unmodifiable(items);

  @protected
  @override
  bool haveSameContents({required Set<E> first, required Set<E> second}) => _equality.equals(first, second);
}
