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
import 'package:fiber_observable/src/values/observable_value.dart';

/// A value computed from other observables or given by a stream, read
/// and followed but never set by hand: it follows its sources.
///
/// `map`, `combineWith`, `Combined`, `ObservableObject.select` and
/// `ObservableMap.watch` give one. It emits only when the result changes,
/// and closes by itself when its sources end; [close] stops it sooner,
/// when the screen that reads it goes away first.
///
/// It hears about a change of its sources at the next microtask, as every
/// listener does, so [value] gives the result of before until then. For a
/// result read from the source each time it is asked for, use `select`.
///
/// ```dart
/// final isOffline = isReachable.map((isReachable) => !isReachable);
/// isOffline.value;
/// isOffline.stream.listen(showBanner);
/// ```
final class ObservableDerived<T> implements Observable<T> {
  final ObservableValue<T> _value;

  /// An observable of [initial], then of each value of [source], for a
  /// value that another stream gives, such as the position of a player.
  ///
  /// When [isDistinct] is `true`, a value equal to the value now reaches no
  /// listener. It closes by itself when [source] ends.
  ///
  /// ```dart
  /// final position = ObservableDerived.fromStream(
  ///   source: player.positions,
  ///   initial: Duration.zero,
  /// );
  /// ```
  ObservableDerived.fromStream({required Stream<T> source, required T initial, bool isDistinct = true})
    : _value = ObservableValue<T>.fromStream(source: source, initial: initial, isDistinct: isDistinct);

  @override
  T get value => _value.value;

  @override
  Stream<T> get stream => _value.stream;

  /// Whether it stopped, after [close] or the end of its sources.
  bool get isClosed => _value.isClosed;

  /// Stops following the sources and ends [stream]. Closing it again does
  /// nothing.
  Future<void> close() => _value.close();
}
