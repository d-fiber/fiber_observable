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
/// store.prices; // throws NotInitializedError: PricesStore is not initialized: await initialize() first.
/// await store.initialize();
/// store.prices; // reads
/// ```
///
/// A class that mixes in `Initializable` gets it from `checkInitialized()`.
/// A static facade or an extension type, whose `runtimeType` does not say
/// what it is, throws it with its own [name], and a state with another way
/// out gives its [remedy]:
///
/// ```dart
/// throw NotInitializedError(name: 'Database'); // Database is not initialized: await initialize() first.
/// throw NotInitializedError(name: 'JobsDao', remedy: 'lease a new one from Database.lease()');
/// ```
final class NotInitializedError extends Error {
  /// The name of what is not initialized, such as a class or a facade.
  final String name;

  /// What to write instead, such as `await initialize() first`.
  final String remedy;

  /// The error of a member of [name] called before its setup completed,
  /// which [remedy] tells how to fix.
  NotInitializedError({required this.name, this.remedy = 'await initialize() first'});

  /// What went wrong and what to write instead.
  String get message => '$name is not initialized: $remedy.';

  @override
  String toString() => 'NotInitializedError: $message';
}
