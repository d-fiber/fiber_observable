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

import 'package:fiber_observable/src/values/observable_or_null.dart';

/// A `bool` that may be missing, `null` by default, such as a choice the
/// user has not made yet.
///
/// [toggle] acts on the value when there is one; while the value is
/// `null`, it does nothing, as no side is there to flip. [set] always sets
/// the value, and `clear` brings it back to `null`.
///
/// ```dart
/// final acceptsNews = ObservableBooleanOrNull();
/// acceptsNews.toggle(); // still null
/// acceptsNews.set(true);
/// acceptsNews.toggle(); // false
/// ```
final class ObservableBooleanOrNull extends ObservableOrNull<bool> {
  /// An observable of [isTrue], `null` when none is given.
  ObservableBooleanOrNull([bool? isTrue]) : super(value: isTrue);

  /// Whether the value is `true`; `false` while it is `null`.
  bool get isTrue => value == true;

  /// Whether the value is `false`; `false` while it is `null`.
  bool get isFalse => value == false;

  /// Turns `true` into `false` and `false` into `true`; does nothing while
  /// the value is `null`.
  void toggle() => changePresent((value) => !value);

  /// Sets the value to [isTrue], such as `acceptsNews.set(true)`.
  void set(bool isTrue) => update((_) => isTrue);
}
