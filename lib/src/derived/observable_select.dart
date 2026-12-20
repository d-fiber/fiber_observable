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
import 'package:fiber_parity/fiber_parity.dart';

/// A part of the value of any [Observable], followed only while someone
/// listens.
extension ObservableSelectExtension<T> on Observable<T> {
  /// The part [select] picks of this value: read now with `value`, and
  /// followed with `stream`, which tells only when the part changes.
  ///
  /// It holds nothing and follows nothing by itself: `value` asks [select]
  /// at each read, and each listener of `stream` follows this observable
  /// until it cancels. A provider that stores its subscription frees
  /// everything when it is disposed, and there is nothing to close. Keep
  /// [select] quick and without side effects.
  ///
  /// The part is compared by content, as `Parity` compares: a list made
  /// again with the same items tells nothing.
  ///
  /// ```dart
  /// final count = tasks.select((tasks) => tasks.length);
  /// count.stream.listen(_onCount).store(this);
  /// ```
  ///
  /// `ObservableObject` and `ObservableObjectOrNull` have a `select` of
  /// their own, which follows at once and must be closed.
  Observable<R> select<R>(R Function(T value) select) => _SelectedObservable<T, R>(source: this, select: select);
}

/// The text of an observable that may hold none.
extension ObservableNullableStringExtension on Observable<String?> {
  /// The text, or `''` when there is none, followed as [select] follows.
  ///
  /// ```dart
  /// Observable<String> get name => _name.orEmpty;
  /// ```
  Observable<String> get orEmpty => select((value) => value ?? '');
}

/// The whole number of an observable that may hold none.
extension ObservableNullableIntExtension on Observable<int?> {
  /// The number, or `0` when there is none, followed as [select] follows.
  ///
  /// ```dart
  /// Observable<int> get unread => _unread.orZero;
  /// ```
  Observable<int> get orZero => select((value) => value ?? 0);
}

/// The decimal number of an observable that may hold none.
extension ObservableNullableDoubleExtension on Observable<double?> {
  /// The number, or `0.0` when there is none, followed as [select]
  /// follows.
  ///
  /// ```dart
  /// Observable<double> get progress => _progress.orZero;
  /// ```
  Observable<double> get orZero => select((value) => value ?? 0.0);
}

/// The values of an observable that may hold none.
extension ObservableNullableExtension<T extends Object> on Observable<T?> {
  /// The values that are not `null`: the value now when there is one, then
  /// each change to a value.
  ///
  /// A stream rather than an observable, since an observable always holds
  /// a value and this one may have none yet.
  ///
  /// ```dart
  /// _session.user.whereNotNull().listen(_onUser).store(this);
  /// ```
  Stream<T> whereNotNull() => Stream<T>.multi((listener) {
    final current = value;
    if (current != null) listener.add(current);
    final subscription = changesOf(this).listen(
      (next) {
        if (next != null) listener.add(next);
      },
      onError: listener.addError,
      onDone: listener.close,
    );
    listener.onCancel = subscription.cancel;
  });
}

const DeepEquality _equality = DeepEquality();

final class _SelectedObservable<T, R> implements Observable<R> {
  final Observable<T> source;
  final R Function(T value) pick;

  const _SelectedObservable({required this.source, required R Function(T value) select}) : pick = select;

  @override
  R get value => pick(source.value);

  @override
  Stream<R> get stream => Stream<R>.multi((listener) {
    var isEmitted = false;
    late R emitted;
    void emit(T next) {
      final R part;
      try {
        part = pick(next);
      } on Object catch (error, stackTrace) {
        isEmitted = false;
        listener.addError(error, stackTrace);
        return;
      }
      if (isEmitted && _equality.equals(emitted, part)) return;
      emitted = part;
      isEmitted = true;
      listener.add(part);
    }

    try {
      emit(source.value);
    } on Object catch (error, stackTrace) {
      listener.addError(error, stackTrace);
    }
    final subscription = changesOf(source).listen(emit, onError: listener.addError, onDone: listener.close);
    listener.onCancel = subscription.cancel;
  });
}
