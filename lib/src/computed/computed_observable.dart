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

import 'package:fiber_observable/src/computed/observable_equality.dart';
import 'package:fiber_observable/src/core/observable.dart';
import 'package:fiber_observable/src/core/same_value.dart';

/// A value read where it lives, such as a count of rows in a database,
/// rather than held in memory: [value] reads it now, and [stream] reads it
/// again each time it may have changed.
///
/// Use it for a value already stored somewhere else. Copying it into a
/// `MutableObservable` would mean writing it twice, and the two copies
/// drift apart as soon as one write forgets the other. Here you give how
/// to read the value and a stream that tells when it may have changed:
///
/// ```dart
/// final pendingCount = ComputedObservable<int>(
///   read: store.countPending,
///   changes: () => store.writes,
/// );
///
/// pendingCount.value;               // 3, read now
/// pendingCount.stream.listen(show); // 3, then each new count
/// ```
///
/// A burst of changes told at once leads to a single read, and a listener
/// hears only about values that differ from the last one it got.
base class ComputedObservable<T> implements Observable<T> {
  final T Function() _read;
  final Stream<void> Function() _changes;
  final ObservableEquality<T> _same;

  /// The value read when a listener starts, then each new value after a
  /// change, for as long as the changes go on.
  ///
  /// The stream ends when the changes end. A change told in the same turn
  /// as that end is not read: read [value] once more if the last value
  /// matters, such as the count of a store that closes.
  ///
  /// A read that throws reaches the listener as an error, and the stream
  /// goes on with the next read. Any number of listeners may follow it. A
  /// paused listener reads nothing: when it resumes, it reads once if a
  /// change came meanwhile, and gets only the value of now.
  @override
  late final Stream<T> stream = Stream<T>.multi(
    (listener) => _Following<T>(observable: this, listener: listener).start(),
  );

  /// An observable of what [read] gives, read again after each event of
  /// the stream [changes] gives.
  ///
  /// [changes] is called for each new listener and must not throw; it
  /// gives `Stream.empty()` when there is nothing to follow. [same] tells
  /// whether two reads give the same value, with `==` by default, two NaN
  /// counted as the same on every platform.
  ComputedObservable({
    required T Function() read,
    required Stream<void> Function() changes,
    ObservableEquality<T>? same,
  }) : _read = read,
       _changes = changes,
       _same = same ?? isSameValue;

  /// The value read now, each time it is asked for.
  ///
  /// Throws what the read throws, such as the error of a service that is
  /// not initialized.
  @override
  T get value => _read();
}

/// The state of one listener of a [ComputedObservable].
final class _Following<T> {
  final ComputedObservable<T> observable;
  final MultiStreamController<T> listener;
  late final StreamSubscription<void> _changes;
  late T _emitted;
  bool _isEmitted = false;
  bool _isReadScheduled = false;
  bool _isStopped = false;
  bool _isStale = false;

  _Following({required this.observable, required this.listener});

  void start() {
    _readAndEmit();
    _changes = observable._changes().listen((_) => _scheduleRead(), onError: listener.addError, onDone: _end);
    listener
      ..onCancel = _cancel
      ..onResume = _resume;
  }

  void _scheduleRead() {
    if (_isReadScheduled) return;
    _isReadScheduled = true;
    _pendingReads.add(_readAgain);
  }

  /// Reads now, unless the listener is paused: a paused listener would only
  /// pile up values it no longer needs, so it reads once when it resumes.
  void _readAgain() {
    _isReadScheduled = false;
    if (_isStopped) return;
    if (listener.isPaused) {
      _isStale = true;
      return;
    }
    _readAndEmit();
  }

  void _resume() {
    if (!_isStale) return;
    _isStale = false;
    _scheduleRead();
  }

  void _readAndEmit() {
    final T next;
    try {
      next = observable._read();
    } on Object catch (error, stackTrace) {
      _isEmitted = false;
      listener.addError(error, stackTrace);
      return;
    }
    if (_isEmitted && observable._same(_emitted, next)) return;
    _emitted = next;
    _isEmitted = true;
    listener.add(next);
  }

  void _end() {
    _isStopped = true;
    unawaited(listener.close());
  }

  Future<void> _cancel() {
    _isStopped = true;
    return _changes.cancel();
  }
}

/// The one queue of the reads waiting for their microtask.
final _PendingReads _pendingReads = _PendingReads();

/// The reads asked for since the last microtask, run together in one.
///
/// A change told to two hundred listeners would otherwise schedule two
/// hundred microtasks.
final class _PendingReads {
  List<void Function()> _reads = [];

  void add(void Function() read) {
    if (_reads.isEmpty) {
      scheduleMicrotask(_runAll);
    }
    _reads.add(read);
  }

  void _runAll() {
    final reads = _reads;
    _reads = [];
    for (final read in reads) {
      read();
    }
  }
}
