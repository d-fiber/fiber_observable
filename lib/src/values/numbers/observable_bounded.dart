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

import 'package:fiber_observable/src/errors/observable_error.dart';
import 'package:fiber_observable/src/values/numbers/number_bounds.dart';
import 'package:fiber_observable/src/values/observable_value.dart';

/// A number kept between [min] and [max] when they are given, the common
/// base of `ObservableInt`, `ObservableDouble` and `ObservableNum`.
///
/// A value set out of the bounds is brought back to the nearest bound, so
/// a view never shows a quantity of 12 when the cart takes 9 at most.
///
/// ```dart
/// final quantity = ObservableInt(value: 1, min: 1, max: 9);
/// quantity.value = 42; // 9
/// quantity.isAtMax; // true
/// ```
abstract base class ObservableBounded<T extends num> extends ObservableValue<T> {
  /// The smallest value this observable takes, `null` for no lower bound.
  final T? min;

  /// The largest value this observable takes, `null` for no upper bound.
  final T? max;

  /// An observable of [value], brought between [min] and [max].
  ///
  /// Throws an [ObservableInvalidBoundsError] when [min] is greater than
  /// [max] or either one is NaN, and an [ObservableNotANumberError] when
  /// [value] is NaN while a bound is given.
  ObservableBounded({required T value, this.min, this.max, super.isDistinct})
    : super(
        value: checkedInitialNumber<T>(value: value, min: min, max: max),
      );

  /// Makes [value], brought between [min] and [max], the value now.
  ///
  /// Throws an [ObservableNotANumberError] when [value] is NaN while a
  /// bound is given.
  @override
  set value(T value) => super.value = clampNumber<T>(value: value, min: min, max: max);

  /// Whether the value is [min], so that it cannot go down.
  bool get isAtMin => value == min;

  /// Whether the value is [max], so that it cannot go up.
  bool get isAtMax => value == max;
}
