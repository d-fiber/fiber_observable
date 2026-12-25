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

/// A member was called on an object whose `initialize` has not completed.
///
/// It is a mistake in the code that calls the member, so it is an [Error]
/// to fix, not an exception to catch: await `initialize()` before reading
/// or changing the object. A test matches it with
/// `throwsA(isA<NotInitializedError>())`.
///
/// ```dart
/// final store = PricesStore();
/// store.prices; // throws NotInitializedError
/// await store.initialize();
/// store.prices; // reads
/// ```
final class NotInitializedError extends Error {
  /// The class of the object that is not initialized.
  final Type type;

  /// The error of a member called on an object of [type] before its
  /// `initialize` completed.
  NotInitializedError(this.type);

  /// What went wrong and what to write instead.
  String get message => '$type is not initialized: await initialize() first.';

  @override
  String toString() => 'NotInitializedError: $message';
}
