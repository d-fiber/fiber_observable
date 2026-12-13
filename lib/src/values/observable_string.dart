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

/// A `String`, such as the text of a search field.
///
/// ```dart
/// final query = ObservableString();
/// query.append('par');
/// final hasQuery = query.map((text) => text.isNotEmpty);
/// ```
final class ObservableString extends ObservableValue<String> {
  /// An observable of [value], empty when none is given.
  ObservableString([String value = '']) : super(value: value);

  /// The number of characters.
  int get length => value.length;

  /// Whether the text is empty.
  bool get isEmpty => value.isEmpty;

  /// Whether the text has at least one character.
  bool get isNotEmpty => value.isNotEmpty;

  /// Whether the text holds nothing but white space.
  bool get isBlank => value.trim().isEmpty;

  /// Adds [text] at the end.
  void append(String text) => value = '$value$text';

  /// Adds [text] at the start.
  void prepend(String text) => value = '$text$value';

  /// Replaces every [from] with [to].
  void replaceAll({required Pattern from, required String to}) => value = value.replaceAll(from, to);

  /// Removes the white space at both ends.
  void trim() => value = value.trim();

  /// Empties the text.
  void clear() => value = '';
}
