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

import 'package:fiber_observable/src/values/observable_value.dart';
import 'package:meta/meta.dart';

/// A value that may be missing, `null` until one is set, the base of the
/// `OrNull` variants of the typed values.
///
/// It is not exported: an app uses `ObservableBooleanOrNull`,
/// `ObservableStringOrNull`, `ObservableIntOrNull`, `ObservableDoubleOrNull`,
/// `ObservableNumOrNull`, `ObservableEnumOrNull` or `ObservableObjectOrNull`.
abstract base class ObservableOrNull<T extends Object> extends ObservableValue<T?> {
  /// An observable of [value], `null` when none is given.
  ObservableOrNull({T? value, super.isDistinct}) : super(value: value);

  /// Whether there is a value.
  bool get isSet => value != null;

  /// Whether there is no value.
  bool get isNull => value == null;

  /// The value, or [fallback] when there is none.
  ///
  /// ```dart
  /// final label = title.valueOr('Untitled');
  /// ```
  T valueOr(T fallback) => value ?? fallback;

  /// Removes the value, which becomes `null`.
  void clear() => value = null;

  /// Sets the value to what [change] makes of the value now, when there is
  /// one; does nothing while the value is `null`, for the methods of a
  /// subclass that act on the value.
  @protected
  void changePresent(T Function(T value) change) {
    final current = value;
    if (current == null) return;
    value = changing(() => change(current));
  }
}
