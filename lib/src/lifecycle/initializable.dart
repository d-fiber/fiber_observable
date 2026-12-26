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
import 'package:fiber_observable/src/lifecycle/not_initialized_error.dart';
import 'package:fiber_observable/src/values/observable_boolean.dart';
import 'package:meta/meta.dart';

/// The setup lifecycle of a class that is built cheaply, then set up by an
/// `initialize` method: a flag to read and follow, one setup at a time, a
/// typed error before setup, and a teardown that allows a new setup.
///
/// The constructor does no I/O; the class writes its own `initialize` and
/// `dispose`, with the parameters it needs, on top of [initializing] and
/// [disposing], and calls [checkInitialized] first in each member that
/// needs the setup:
///
/// ```dart
/// final class PricesStore with Initializable {
///   late Database _database;
///
///   Future<void> initialize({required String path}) =>
///       initializing(() async => _database = await Database.connect(path));
///
///   List<Price> get prices {
///     checkInitialized();
///     return _database.prices();
///   }
///
///   Future<void> dispose() => disposing(() => _database.close());
/// }
///
/// final store = PricesStore();
/// await store.initialize(path: 'prices.db');
/// store.isInitialized.value; // true
/// await store.dispose();
/// store.isInitialized.value; // false
/// ```
///
/// The lifecycle:
///
/// - a member that calls [checkInitialized] before `initialize` completed
///   throws a [NotInitializedError];
/// - `initialize` called again after it completed returns at once, and the
///   arguments of that second call are ignored;
/// - two `initialize` calls at the same time share one setup;
/// - a setup that throws leaves [isInitialized] `false`, and a later
///   `initialize` tries again: the setup cleans up what it made before it
///   throws;
/// - `initialize` after `dispose` sets the object up again;
/// - `dispose` before `initialize`, or twice, does nothing;
/// - `dispose` while `initialize` runs waits for it to end, then disposes;
/// - `initialize` while `dispose` runs waits for it to end, then sets up;
/// - [isInitialized] is never closed, so a listener sees `true`, `false`,
///   `true` across two cycles.
mixin Initializable {
  final ObservableBoolean _isInitialized = ObservableBoolean();
  Future<void>? _setup;
  Future<void>? _teardown;

  /// `false` until `initialize` completes, `false` again after `dispose`.
  ///
  /// A test or a screen waits for the setup with
  /// `isInitialized.stream.firstWhere((isInitialized) => isInitialized)`.
  Observable<bool> get isInitialized => _isInitialized.observable();

  /// Runs [setup] once, for the class's own `initialize`.
  ///
  /// A call while [setup] runs gets the same future, a call after it
  /// completed returns at once without running the [setup] it is given, a
  /// call after it threw runs the new [setup]. [isInitialized] turns `true`
  /// once [setup] completes.
  ///
  /// ```dart
  /// Future<void> initialize({required String path}) =>
  ///     initializing(() async => _database = await Database.connect(path));
  /// ```
  @protected
  Future<void> initializing(Future<void> Function() setup) {
    final running = _setup;
    if (running != null) return running;
    if (_isInitialized.isTrue && _teardown == null) return Future<void>.value();
    final done = Completer<void>();
    _setup = done.future;
    unawaited(_initialize(setup: setup, done: done));
    return done.future;
  }

  /// Throws a [NotInitializedError] naming the class when `initialize` has
  /// not completed, or when `dispose` completed since.
  ///
  /// ```dart
  /// List<Price> get prices {
  ///   checkInitialized();
  ///   return _database.prices();
  /// }
  /// ```
  @protected
  void checkInitialized() {
    if (_isInitialized.isFalse) {
      throw NotInitializedError(name: '$runtimeType');
    }
  }

  /// Runs [teardown] once the setup has ended, for the class's own
  /// `dispose`, then allows a new `initialize`.
  ///
  /// Does nothing when the object is not initialized, or when its setup
  /// threw. A call while a teardown runs gets the same future.
  /// [isInitialized] turns `false` once [teardown] ends, even when it
  /// throws.
  ///
  /// ```dart
  /// Future<void> dispose() => disposing(() => _database.close());
  /// ```
  @protected
  Future<void> disposing(Future<void> Function() teardown) {
    final running = _teardown;
    if (running != null) return running;
    if (_setup == null && _isInitialized.isFalse) return Future<void>.value();
    final done = Completer<void>();
    _teardown = done.future;
    unawaited(_dispose(teardown: teardown, done: done));
    return done.future;
  }

  // `_setup` and `_teardown` hold a future only while it runs, and nothing
  // here awaits a future that has already ended: an ended future tells its
  // listeners in the zone it was made in, such as the fake async zone of a
  // widget test body, which nothing drives once the tear-down runs.
  Future<void> _initialize({required Future<void> Function() setup, required Completer<void> done}) async {
    try {
      final teardown = _teardown;
      if (teardown != null) await _ended(teardown);
      await setup();
      _setup = null;
      _isInitialized.set(true);
      done.complete();
    } on Object catch (error, stackTrace) {
      _setup = null;
      done.completeError(error, stackTrace);
    }
  }

  Future<void> _dispose({required Future<void> Function() teardown, required Completer<void> done}) async {
    try {
      final setup = _setup;
      if (setup != null) await _ended(setup);
      if (_isInitialized.isTrue) {
        try {
          await teardown();
        } finally {
          _isInitialized.set(false);
        }
      }
      _teardown = null;
      done.complete();
    } on Object catch (error, stackTrace) {
      _teardown = null;
      done.completeError(error, stackTrace);
    }
  }

  /// Ends when [running] ends, whether it completed or threw: the caller of
  /// `initialize` or `dispose` gets its error, the other one only waits.
  static Future<void> _ended(Future<void> running) async {
    try {
      await running;
    } on Object {
      return;
    }
  }
}
