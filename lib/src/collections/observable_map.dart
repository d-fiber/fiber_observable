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
import 'package:fiber_observable/src/derived/observable_derived.dart';
import 'package:meta/meta.dart';

const MapEquality<Object?, Object?> _equality = MapEquality<Object?, Object?>(
  keys: SameValueEquality(),
  values: SameValueEquality(),
);

/// A map changed key by key.
///
/// Use it for prices by currency that screens show and follow.
///
/// ```dart
/// final prices = ObservableMap<String, double>();
/// prices['eur'] = 12;
/// prices.update(key: 'eur', change: (price) => price * 1.2);
/// final euro = prices.key('eur');
/// ```
final class ObservableMap<K, V> extends ObservableCollection<Map<K, V>> {
  /// An observable map of [entries], empty when none are given.
  ObservableMap([Map<K, V> entries = const {}]) : super(Map<K, V>.unmodifiable(entries));

  @override
  int get length => value.length;

  /// The value of [key], `null` when there is none.
  V? operator [](K key) => value[key];

  /// Sets the value of [key] to [entry].
  void operator []=(K key, V entry) => modify((map) => map[key] = entry);

  /// Whether [key] has a value.
  bool containsKey(K key) => value.containsKey(key);

  /// Adds every entry of [entries], replacing the values of their keys.
  void addAll(Map<K, V> entries) => modify((map) => map.addAll(entries));

  /// The value of [key], set to what [ifAbsent] gives when there is none.
  V putIfAbsent({required K key, required V Function() ifAbsent}) {
    late V entry;
    modify((map) => entry = map.putIfAbsent(key, ifAbsent));
    return entry;
  }

  /// Replaces the value of [key] with what [change] makes of it, or sets it
  /// to what [ifAbsent] gives when there is none.
  ///
  /// Throws an [ArgumentError] when [key] has no value and [ifAbsent] is
  /// `null`.
  void update({required K key, required V Function(V entry) change, V Function()? ifAbsent}) =>
      modify((map) => map.update(key, change, ifAbsent: ifAbsent));

  /// Removes [key], and returns its value, `null` when there was none.
  V? remove(K key) {
    V? removed;
    modify((map) => removed = map.remove(key));
    return removed;
  }

  /// Removes every entry [test] accepts.
  void removeWhere(bool Function(K key, V entry) test) => modify((map) => map.removeWhere(test));

  /// Removes every entry.
  void clear() => value = const {};

  /// The value of [key], `null` while there is none, updated only when
  /// that value changes, read-only.
  ///
  /// It closes with this map, or sooner with its own `close()`.
  ///
  /// ```dart
  /// final euro = prices.key('eur');
  /// euro.value; // 12.0, or null when 'eur' has no price
  /// euro.stream.listen(show); // 12.0, then each new price of 'eur'
  /// ```
  ObservableDerived<V?> key(K key) =>
      ObservableDerived<V?>.fromStream(source: stream.skip(1).map((map) => map[key]), initial: value[key]);

  @protected
  @override
  Map<K, V> modifiableCopyOf(Map<K, V> entries) => Map<K, V>.of(entries);

  @protected
  @override
  Map<K, V> unmodifiableCopyOf(Map<K, V> entries) => Map<K, V>.unmodifiable(entries);

  @protected
  @override
  bool haveSameContents({required Map<K, V> first, required Map<K, V> second}) => _equality.equals(first, second);
}
