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

import 'package:fiber_observable/src/core/mutable_observable.dart';
import 'package:fiber_observable/src/errors/observable_error.dart';
import 'package:meta/meta.dart';

/// A collection changed piece by piece, the common base of
/// `ObservableList`, `ObservableMap` and `ObservableSet`.
///
/// Its [value] is unmodifiable, so nothing changes it behind the back of
/// the screens: changes go through its methods. Each change gives a new
/// collection, so a state that compares with `==` sees it, and a change
/// that leaves the contents as they were reaches no listener.
abstract base class ObservableCollection<C> extends MutableObservable<C> {
  /// An observable of [contents], which the subclass has already made
  /// unmodifiable.
  ObservableCollection(super.contents);

  /// Replaces the whole contents with a copy of [contents].
  set value(C contents) => _publish(changing(() => unmodifiableCopyOf(contents)));

  /// The number of items, or of entries for a map.
  int get length;

  /// Whether the collection holds nothing.
  bool get isEmpty => length == 0;

  /// Whether the collection holds at least one item.
  bool get isNotEmpty => length != 0;

  @override
  void reset() => _publish(initial);

  /// Makes several changes with [change], which the listeners hear about
  /// as one.
  ///
  /// Changing this observable from inside [change] throws an
  /// [ObservableReentrantChangeError].
  ///
  /// ```dart
  /// jobs.modify((items) => items
  ///   ..removeWhere((job) => job.isDone)
  ///   ..sort(byDate));
  /// ```
  void modify(void Function(C contents) change) {
    final copy = modifiableCopyOf(value);
    _publish(
      changing(() {
        change(copy);
        return unmodifiableCopyOf(copy);
      }),
    );
  }

  /// A copy of [contents] that [modify] can change.
  @protected
  C modifiableCopyOf(C contents);

  /// A copy of [contents] that nothing can change.
  @protected
  C unmodifiableCopyOf(C contents);

  /// Whether [first] and [second] hold the same contents, compared with
  /// `==` item by item.
  @protected
  bool haveSameContents({required C first, required C second});

  void _publish(C next) {
    if (haveSameContents(first: next, second: value)) return;
    emit(next);
  }
}
