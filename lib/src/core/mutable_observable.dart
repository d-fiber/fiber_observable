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

import 'dart:async';

import 'package:fiber_observable/src/core/observable.dart';
import 'package:fiber_observable/src/errors/observable_error.dart';
import 'package:meta/meta.dart';
import 'package:rxdart/rxdart.dart';

/// A value that its owner changes and that screens follow: [value] now, and
/// [stream] for the value now then every change.
///
/// It is the common base of the observables you create; pick the one that
/// matches the state:
///
/// - the values replaced whole: `ObservableBoolean`, `ObservableString`,
///   `ObservableEnum`, `ObservableObject`, and the numbers kept in a range,
///   `ObservableInt`, `ObservableDouble` and `ObservableNum`, each with an
///   `OrNull` variant, such as `ObservableIntOrNull`, for a value that may
///   be missing;
/// - the collections: `ObservableList`, changed item by item
///   (`jobs.add(job)`), `ObservableMap`, changed key by key
///   (`prices['eur'] = 12`), and `ObservableSet` (`selection.toggle(id)`).
///
/// A change that leaves the value as it was reaches no listener. Keep the
/// observable private in its service, hand out [observable], and call
/// [close] when the service is disposed:
///
/// ```dart
/// final _jobs = ObservableList<Job>();
///
/// Observable<List<Job>> get jobs => _jobs.observable();
///
/// Future<void> dispose() => _jobs.close();
/// ```
abstract base class MutableObservable<T> implements Observable<T> {
  /// The value it was created with, which [reset] gives back.
  final T initial;
  final BehaviorSubject<T> _subject;
  final List<StreamSubscription<Object?>> _followed = [];
  bool _isChanging = false;

  /// An observable of [value], which is also its [initial] value.
  MutableObservable(T value) : initial = value, _subject = BehaviorSubject<T>.seeded(value);

  @override
  T get value => _subject.value;

  @override
  Stream<T> get stream => _subject.stream;

  /// Whether [close] was called, after which a change throws an
  /// [ObservableClosedError].
  bool get isClosed => _subject.isClosed;

  /// Gives back [initial] as the value now, for a sign-out or a cleared
  /// form.
  void reset();

  /// A read-only view of this observable, to hand out of the class that
  /// owns it so that only that class changes it.
  // Named for what it gives, so a getter reads `_jobs.observable()`.
  // ignore: use_to_and_as_if_applicable
  Observable<T> observable() => _ObservableView(this);

  /// Stops this observable once nothing changes it anymore: its [stream]
  /// ends, and any change after it throws an [ObservableClosedError].
  ///
  /// The observables made from this one, with `map`, `where` or `mapItems`,
  /// close with it. Closing it again does nothing.
  Future<void> close() async {
    final followed = [..._followed];
    _followed.clear();
    await Future.wait([for (final subscription in followed) subscription.cancel()]);
    if (!_subject.isClosed) {
      await _subject.close();
    }
  }

  /// Makes [value] the value now and sends it to the listeners, for the
  /// methods of a subclass that change it.
  ///
  /// Throws an [ObservableClosedError] once [close] was called, and an
  /// [ObservableReentrantChangeError] while [changing] runs.
  @protected
  void emit(T value) {
    if (_subject.isClosed) {
      throw ObservableClosedError(runtimeType);
    }
    if (_isChanging) {
      throw ObservableReentrantChangeError(runtimeType);
    }
    _subject.add(value);
  }

  /// Runs [change], a function the app gave to a change of this
  /// observable, and returns what it gives.
  ///
  /// A subclass wraps every app function with it, so that a change of this
  /// observable made inside the function throws an
  /// [ObservableReentrantChangeError] instead of being silently lost.
  @protected
  R changing<R>(R Function() change) {
    if (_isChanging) {
      throw ObservableReentrantChangeError(runtimeType);
    }
    _isChanging = true;
    try {
      return change();
    } finally {
      _isChanging = false;
    }
  }

  /// Gives each value of [source] to [onValue] until [source] ends, for a
  /// subclass whose value comes from another stream.
  ///
  /// This observable closes when [source] ends. An error of [source] is not
  /// caught: it reaches the zone the observable was made in.
  ///
  /// Throws an [ObservableClosedError] once [close] was called.
  @protected
  void follow<S>({required Stream<S> source, required void Function(S value) onValue}) {
    if (_subject.isClosed) {
      throw ObservableClosedError(runtimeType);
    }
    _followed.add(source.listen(onValue, onDone: () => unawaited(close())));
  }
}

/// A read-only view of [_observable].
final class _ObservableView<T> implements Observable<T> {
  final MutableObservable<T> _observable;

  const _ObservableView(this._observable);

  @override
  T get value => _observable.value;

  @override
  Stream<T> get stream => _observable.stream;
}
