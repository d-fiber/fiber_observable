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

import 'package:fiber_observable/src/values/numbers/observable_bounded_or_null.dart';

/// A `int` that may be missing, `null` by default, kept between [min] and
/// [max] when there is one, such as a rating that the user has not given yet.
///
/// Like `ObservableInt`, it clamps each value set, and [increment] and
/// [decrement] act on the value when there is one; while the value is
/// `null`, they do nothing.
///
/// ```dart
/// final rating = ObservableIntOrNull(min: 1, max: 5);
/// rating.increment(); // still null
/// rating.value = 3;
/// rating.increment(); // 4
/// ```
final class ObservableIntOrNull extends ObservableBoundedOrNull<int> {
  /// An observable of [value], `null` when none is given, brought between
  /// [min] and [max] otherwise.
  ObservableIntOrNull({super.value, super.min, super.max, super.isDistinct});

  /// Adds [by] to the value, stopping at [max]; does nothing while the
  /// value is `null`.
  void increment([int by = 1]) => changePresent((value) => value + by);

  /// Takes [by] from the value, stopping at [min]; does nothing while the
  /// value is `null`.
  void decrement([int by = 1]) => changePresent((value) => value - by);
}
