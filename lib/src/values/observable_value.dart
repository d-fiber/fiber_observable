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

import 'package:fiber_observable/src/core/mutable_observable.dart';
import 'package:fiber_observable/src/core/same_value.dart';
import 'package:fiber_observable/src/errors/observable_error.dart';

/// A value replaced whole, the base of the typed values of this package.
///
/// It is not exported: an app picks the typed value that matches its
/// state, `ObservableBoolean`, `ObservableString`, `ObservableInt`,
/// `ObservableDouble`, `ObservableNum`, `ObservableEnum`,
/// `ObservableObject`, or their `OrNull` variant for a value that may be
/// missing, and they bring `value =`, `update`, `refresh`, `reset` and
/// `isDistinct` from here. A derived value, made with `map` or `Combined`,
/// wraps one in a read-only `ObservableDerived`.
base class ObservableValue<T> extends MutableObservable<T> {
  /// Whether a value equal to the value now is left out, `true` by default.
  ///
  /// Equal means `==`, and two NaN are equal too. As with `==`, `0.0` and
  /// `-0.0` are the same value, so setting one over the other tells no
  /// listener; give `isDistinct: false` to tell every value set.
  final bool isDistinct;

  /// An observable of [value], until the next one is set.
  ///
  /// When [isDistinct] is `true`, setting a value equal to the value now
  /// reaches no listener; set it to `false` for an event that counts each
  /// time, such as a tap.
  ObservableValue({required T value, this.isDistinct = true}) : super(value);

  /// An observable of [initial], then of each value of [source], for a
  /// value that another stream gives.
  ///
  /// It closes by itself when [source] ends.
  factory ObservableValue.fromStream({required Stream<T> source, required T initial, bool isDistinct = true}) {
    final observable = ObservableValue<T>(value: initial, isDistinct: isDistinct);
    observable.follow<T>(source: source, onValue: (next) => observable.value = next);
    return observable;
  }

  /// Makes [value] the value now, and tells the listeners unless it equals
  /// the value now and [isDistinct] is `true`.
  ///
  /// Throws an [ObservableClosedError] when the value changes after
  /// `close()`.
  set value(T value) {
    if (isDistinct && isSameValue(value, this.value)) {
      return;
    }
    emit(value);
  }

  /// Replaces the value with what [change] makes of it.
  ///
  /// ```dart
  /// counter.update((count) => count + 1);
  /// ```
  ///
  /// Throws an [ObservableReentrantChangeError] when [change] changes this
  /// observable itself.
  void update(T Function(T value) change) => value = changing(() => change(value));

  /// Tells the listeners again about the value now, for an object changed
  /// in place rather than replaced.
  void refresh() => emit(value);

  @override
  void reset() => value = initial;
}
