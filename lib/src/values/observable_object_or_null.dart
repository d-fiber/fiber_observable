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

import 'package:fiber_observable/src/derived/observable_derive.dart';
import 'package:fiber_observable/src/derived/observable_derived.dart';
import 'package:fiber_observable/src/errors/observable_error.dart';
import 'package:fiber_observable/src/values/observable_or_null.dart';

/// An object that may be missing, `null` by default, such as the item
/// selected in a list, the error to show or the user before sign-in.
///
/// [mutate] acts on the object when there is one; while the value is
/// `null`, it does nothing. [select] gives `null` while the value is
/// `null`.
///
/// ```dart
/// final selected = ObservableObjectOrNull<Job>();
/// selected.value = job;
/// final title = selected.select((job) => job.title);
/// selected.clear();
/// ```
final class ObservableObjectOrNull<T extends Object> extends ObservableOrNull<T> {
  /// An observable of [value], `null` when none is given.
  ObservableObjectOrNull({super.value, super.isDistinct});

  /// Changes the object in place with [change], then tells the listeners,
  /// for a model whose fields are changed rather than copied; does nothing
  /// while the value is `null`.
  ///
  /// Throws an [ObservableReentrantChangeError] when [change] changes this
  /// observable itself.
  void mutate(void Function(T value) change) {
    final current = value;
    if (current == null) return;
    changing(() => change(current));
    refresh();
  }

  /// The part of the object [select] picks, `null` while there is no
  /// object, updated only when that part changes. The part is read-only.
  ///
  /// It follows this object at once, until it is closed: close it when
  /// it is no longer needed. The `select` of other observables follows
  /// only while someone listens.
  ObservableDerived<R?> select<R>(R Function(T value) select) =>
      map<R?>((value) => value == null ? null : select(value));
}
