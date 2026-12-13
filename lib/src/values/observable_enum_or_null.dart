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
import 'package:fiber_observable/src/values/enum_values.dart';
import 'package:fiber_observable/src/values/observable_or_null.dart';

/// One value of an enum or none, `null` by default, such as a filter the
/// user has not picked yet.
///
/// [next] and [previous] go through [values] in their order when there is
/// a value; while the value is `null`, they do nothing, as there is no
/// place to move from.
///
/// ```dart
/// final sort = ObservableEnumOrNull(values: SortOrder.values);
/// sort.next(); // still null
/// sort.value = SortOrder.newest;
/// sort.next(); // SortOrder.oldest
/// ```
final class ObservableEnumOrNull<T extends Enum> extends ObservableOrNull<T> {
  /// Every value it takes besides `null`, in the order [next] goes through
  /// them.
  final List<T> values;

  /// An observable of [value], `null` when none is given, one of [values]
  /// otherwise.
  ///
  /// Throws an [ObservableInvalidValuesError] when [values] is empty or
  /// holds a value twice, and an [ObservableUnlistedValueError] when
  /// [value] is not one of them.
  ObservableEnumOrNull({required List<T> values, super.value, super.isDistinct})
    : values = checkedEnumValues<T>(value: value, values: values);

  /// Makes [value], `null` or one of [values], the value now.
  ///
  /// Throws an [ObservableUnlistedValueError] when [value] is neither.
  @override
  set value(T? value) {
    checkListedEnumValue<T>(value: value, values: values);
    super.value = value;
  }

  /// Whether the value is the first of [values]; `false` while it is
  /// `null`.
  bool get isFirst => value == values.first;

  /// Whether the value is the last of [values]; `false` while it is
  /// `null`.
  bool get isLast => value == values.last;

  /// Moves to the value after this one, the first one after the last one
  /// when [isWrapping] is `true`; stays on the last one otherwise. Does nothing
  /// while the value is `null`.
  void next([bool isWrapping = true]) => _move(step: 1, isWrapping: isWrapping);

  /// Moves to the value before this one, the last one before the first one
  /// when [isWrapping] is `true`; stays on the first one otherwise. Does nothing
  /// while the value is `null`.
  void previous([bool isWrapping = true]) => _move(step: -1, isWrapping: isWrapping);

  void _move({required int step, required bool isWrapping}) {
    final current = value;
    if (current == null) return;
    final moved = steppedEnumValue<T>(value: current, values: values, step: step, isWrapping: isWrapping);
    if (moved != null) value = moved;
  }
}
