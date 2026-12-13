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

/// Checks that some value lies between [min] and [max].
///
/// Throws an [ObservableInvalidBoundsError] when [min] is greater than
/// [max] or either one is NaN.
void checkBounds<N extends num>({N? min, N? max}) {
  final isFaulty =
      (min != null && min.isNaN) || (max != null && max.isNaN) || (min != null && max != null && min > max);
  if (isFaulty) {
    throw ObservableInvalidBoundsError(min: min ?? double.negativeInfinity, max: max ?? double.infinity);
  }
}

/// [value], or the bound it passes when it lies out of [min] and [max].
///
/// Throws an [ObservableNotANumberError] when [value] is NaN while a bound
/// is given.
N clampNumber<N extends num>({required N value, N? min, N? max}) {
  if (value.isNaN && (min != null || max != null)) {
    throw ObservableNotANumberError(min: min, max: max);
  }
  if (min != null && value < min) return min;
  if (max != null && value > max) return max;
  return value;
}

/// [value] brought between [min] and [max], once the bounds are checked,
/// for the first value of a number kept in a range.
///
/// Throws an [ObservableInvalidBoundsError] when the bounds leave no room,
/// and an [ObservableNotANumberError] when [value] is NaN while a bound is
/// given.
N checkedInitialNumber<N extends num>({required N value, N? min, N? max}) {
  checkBounds<N>(min: min, max: max);
  return clampNumber<N>(value: value, min: min, max: max);
}
