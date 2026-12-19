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

/// A value read now and followed after, without the means to change it.
///
/// Use it as the type a service exposes, so that a ViewModel or a Bloc can
/// read [value] to build its first state and follow [stream], while only
/// the service can change the value. Every observable of this package is
/// one, and `observable()` hands out a read-only view:
///
/// ```dart
/// final class NetworkServiceImpl extends ServiceImpl
///     implements NetworkService {
///   final ObservableBoolean _isReachable = ObservableBoolean();
///
///   @override
///   Observable<bool> get isReachable => _isReachable.observable();
/// }
/// ```
abstract interface class Observable<T> {
  /// An observable of [value] now and [stream] after, for a value that
  /// comes from somewhere else than this package, such as a plugin.
  ///
  /// ```dart
  /// final battery = Observable<int>(value: 80, stream: plugin.levels);
  /// ```
  const factory Observable({required T value, required Stream<T> stream}) = _FixedObservable<T>;

  /// An observable of [value] that never changes: its stream ends at once,
  /// with no value.
  ///
  /// Use it where an `Observable` is expected and the value is fixed, such
  /// as a fake service of a test, or a setting the app does not let change
  /// yet.
  ///
  /// ```dart
  /// final counter = FakeCounterService(count: const Observable.constant(3));
  /// counter.count.value; // 3
  /// ```
  const factory Observable.constant(T value) = _ConstantObservable<T>;

  /// The value now.
  T get value;

  /// The values that follow, starting with the value now for every
  /// observable of this package.
  Stream<T> get stream;
}

/// An observable given its value and its stream.
final class _FixedObservable<T> implements Observable<T> {
  @override
  final T value;
  @override
  final Stream<T> stream;

  const _FixedObservable({required this.value, required this.stream});
}

/// An observable whose value never changes.
final class _ConstantObservable<T> implements Observable<T> {
  @override
  final T value;

  const _ConstantObservable(this.value);

  @override
  Stream<T> get stream => Stream<T>.empty();
}
