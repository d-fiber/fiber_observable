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

/// A `bool` set, flipped or read, such as whether a panel is expanded.
///
/// [set] takes the new value, so a flag follows a condition in one call,
/// such as `isOnline.set(response.isOk)`.
///
/// ```dart
/// final isExpanded = ObservableBoolean(false);
/// isExpanded.set(true);
/// isExpanded.toggle(); // false
/// ```
final class ObservableBoolean extends ObservableValue<bool> {
  /// An observable of [isTrue], `false` when none is given.
  ObservableBoolean([bool isTrue = false]) : super(value: isTrue);

  /// Whether the value is `true`.
  bool get isTrue => value;

  /// Whether the value is `false`.
  bool get isFalse => !value;

  /// Turns `true` into `false` and `false` into `true`.
  void toggle() => value = !value;

  /// Sets the value to [isTrue], such as `isExpanded.set(true)`.
  void set(bool isTrue) => update((_) => isTrue);
}
