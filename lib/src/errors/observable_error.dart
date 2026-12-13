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

/// A mistake in the use of an observable, which the app has to fix: each
/// one says what went wrong and what to write instead.
///
/// A test matches the exact class, such as
/// `throwsA(isA<ObservableClosedError>())`.
sealed class ObservableError extends StateError {
  /// The name of the error, as its class is named.
  final String name;

  /// The error named [name], which explains itself with [message].
  ObservableError({required this.name, required String message}) : super(message);

  @override
  String toString() => '$name: $message';
}

/// An observable was changed, or made to follow a stream, after `close()`.
final class ObservableClosedError extends ObservableError {
  /// The error of a change made to the closed observable of type [type].
  ObservableClosedError(Type type)
    : super(
        name: 'ObservableClosedError',
        message:
            'This $type was closed, so it cannot change anymore: close an '
            'observable only once nothing changes it, and check isClosed '
            'where a late change may still come.',
      );
}

/// An observable was changed from inside a function given to one of its
/// own changes, such as `modify`, `update` or the test of `removeWhere`,
/// whose result would then overwrite that inner change.
final class ObservableReentrantChangeError extends ObservableError {
  /// The error of a change nested in another change of the observable of
  /// type [type].
  ObservableReentrantChangeError(Type type)
    : super(
        name: 'ObservableReentrantChangeError',
        message:
            'This $type was changed while one of its changes was running, '
            'which would lose one of them: make both changes in the '
            'function given to modify or update, or one after the other.',
      );
}

/// A number was given a lower bound greater than its upper bound, or a
/// bound that is not a number.
final class ObservableInvalidBoundsError extends ObservableError {
  /// The lower bound given.
  final num min;

  /// The upper bound given.
  final num max;

  /// The error of the bounds [min] and [max], which hold no value.
  ObservableInvalidBoundsError({required this.min, required this.max})
    : super(
        name: 'ObservableInvalidBoundsError',
        message:
            'No value lies between min $min and max $max: give a min that is '
            'not greater than max, and neither one NaN.',
      );
}

/// A number kept between bounds was given NaN, which lies between none.
final class ObservableNotANumberError extends ObservableError {
  /// The lower bound of the number, `null` for none.
  final num? min;

  /// The upper bound of the number, `null` for none.
  final num? max;

  /// The error of NaN given to a number bounded by [min] and [max].
  ObservableNotANumberError({required this.min, required this.max})
    : super(
        name: 'ObservableNotANumberError',
        message:
            'NaN cannot be kept between min $min and max $max: check the '
            'computation that made it before setting the value.',
      );
}

/// An enum observable was given no value to go through, or a value twice.
final class ObservableInvalidValuesError extends ObservableError {
  /// The values given.
  final List<Enum> values;

  /// The error of [values], empty or holding a value twice.
  ObservableInvalidValuesError(this.values)
    : super(
        name: 'ObservableInvalidValuesError',
        message:
            'The values $values cannot be gone through in order: give at least '
            'one value, each one once.',
      );
}

/// An enum observable was given a value that its values do not list.
final class ObservableUnlistedValueError extends ObservableError {
  /// The value given.
  final Enum value;

  /// The values the observable goes through.
  final List<Enum> values;

  /// The error of [value], missing from [values].
  ObservableUnlistedValueError({required this.value, required this.values})
    : super(
        name: 'ObservableUnlistedValueError',
        message:
            '$value is not one of $values, so next and previous could not move '
            'from it: add it to the values or set one of them.',
      );
}
