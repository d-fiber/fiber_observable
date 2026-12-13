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

/// A `String` that may be missing, `null` by default, such as a nickname
/// the user may never give, where an empty text and no text differ.
///
/// [append], [prepend], [replaceAll] and [trim] act on the text when there
/// is one; while the value is `null`, they do nothing. [clear] sets the
/// value to `null`, not to an empty text.
///
/// ```dart
/// final nickname = ObservableStringOrNull();
/// nickname.append('!'); // still null
/// nickname.value = 'Ana';
/// nickname.append('!'); // 'Ana!'
/// ```
final class ObservableStringOrNull extends ObservableOrNull<String> {
  /// An observable of [value], `null` when none is given.
  ObservableStringOrNull([String? value]) : super(value: value);

  /// Adds [text] at the end; does nothing while the value is `null`.
  void append(String text) => changePresent((value) => '$value$text');

  /// Adds [text] at the start; does nothing while the value is `null`.
  void prepend(String text) => changePresent((value) => '$text$value');

  /// Replaces every [from] with [to]; does nothing while the value is
  /// `null`.
  void replaceAll({required Pattern from, required String to}) => changePresent((value) => value.replaceAll(from, to));

  /// Removes the white space at both ends; does nothing while the value is
  /// `null`.
  void trim() => changePresent((value) => value.trim());
}
