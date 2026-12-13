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

/// Checks that [value], when there is one, is one of [values].
///
/// Throws an [ObservableUnlistedValueError] when it is not.
void checkListedEnumValue<T extends Enum>({required T? value, required List<T> values}) {
  if (value != null && !values.contains(value)) {
    throw ObservableUnlistedValueError(value: value, values: values);
  }
}

/// [values], unmodifiable, once checked to hold each value once and to
/// hold [value] when there is one.
///
/// Throws an [ObservableInvalidValuesError] when [values] is empty or
/// holds a value twice, and an [ObservableUnlistedValueError] when [value]
/// is not one of them.
List<T> checkedEnumValues<T extends Enum>({required T? value, required List<T> values}) {
  if (values.isEmpty || values.toSet().length != values.length) {
    throw ObservableInvalidValuesError(List<Enum>.of(values));
  }
  checkListedEnumValue<T>(value: value, values: values);
  return List<T>.unmodifiable(values);
}

/// The value [step] places away from [value] in [values], going round
/// when [isWrapping] is `true`, or `null` when the step would leave [values].
T? steppedEnumValue<T extends Enum>({
  required T value,
  required List<T> values,
  required int step,
  required bool isWrapping,
}) {
  final index = values.indexOf(value) + step;
  if (isWrapping) return values[index % values.length];
  if (index >= 0 && index < values.length) return values[index];
  return null;
}
