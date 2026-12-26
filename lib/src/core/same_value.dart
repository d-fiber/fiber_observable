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

/// Whether [first] and [second] are the same value for a listener: equal by
/// `==`, or both NaN, which `==` never finds equal.
bool isSameValue(Object? first, Object? second) =>
    identical(first, second) || first == second || (first is double && second is double && first.isNaN && second.isNaN);

/// The equality of [isSameValue], for the items of a collection.
final class SameValueEquality implements Equality<Object?> {
  /// The hash code every NaN shares, as they are all the same value.
  static const int _notANumberHash = 0x7FF8000000000;

  /// The equality of [isSameValue].
  const SameValueEquality();

  @override
  bool equals(Object? e1, Object? e2) => isSameValue(e1, e2);

  @override
  int hash(Object? e) => e is double && e.isNaN ? _notANumberHash : e.hashCode;

  @override
  bool isValidKey(Object? o) => true;
}
