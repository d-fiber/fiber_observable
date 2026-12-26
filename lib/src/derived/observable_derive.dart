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

import 'package:fiber_observable/src/core/observable.dart';
import 'package:fiber_observable/src/derived/changes_of.dart';
import 'package:fiber_observable/src/derived/combined.dart';
import 'package:fiber_observable/src/derived/observable_derived.dart';

/// New observables made from the value of any [Observable].
extension ObservableDeriveExtension<T> on Observable<T> {
  /// What [select] makes of this value, kept up to date, and updated only
  /// when the result changes, read-only.
  ///
  /// The result catches up at the next microtask after a change; use
  /// `select` for a result read now.
  ///
  /// ```dart
  /// final isReachable = ObservableBoolean();
  /// final isOffline = isReachable.map((isReachable) => !isReachable);
  /// ```
  ObservableDerived<R> map<R>(R Function(T value) select) =>
      ObservableDerived<R>.fromStream(source: changesOf(this).map(select), initial: select(value));

  /// What [combine] makes of this value and the value of [other], kept up
  /// to date when either changes, read-only.
  ///
  /// The result catches up at the next microtask after a change, as with
  /// `Combined`.
  ///
  /// ```dart
  /// final canSync = isOnline.combineWith(
  ///   other: isLoggedIn,
  ///   combine: (value, other) => value && other,
  /// );
  /// ```
  ObservableDerived<R> combineWith<O, R>({
    required Observable<O> other,
    required R Function(T value, O other) combine,
  }) => Combined.of2<T, O, R>(a: this, b: other, combine: combine);
}
