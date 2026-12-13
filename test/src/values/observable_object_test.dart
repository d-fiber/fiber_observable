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

import 'package:fiber_observable/fiber_observable.dart';
import 'package:test/test.dart';

import '../../support/recorder.dart';

final class _User {
  String name;
  String email;

  _User({required this.name, required this.email});

  _User copyWith([String? name]) => _User(name: name ?? this.name, email: email);
}

void main() {
  test('update replaces an immutable object with its copy', () async {
    // Arrange
    final user = ObservableObject(
      value: _User(name: 'Ana', email: 'a@b.c'),
    );
    final recorder = Recorder(user.stream);

    // Act
    user.update((user) => user.copyWith('Léa'));
    await Recorder.flush();

    // Assert
    expect(user.value.name, 'Léa');
    expect(recorder.values, hasLength(2));
  });

  test('mutate emits an object changed in place', () async {
    // Arrange
    final user = ObservableObject(
      value: _User(name: 'Ana', email: 'a@b.c'),
    );
    final first = user.value;
    final recorder = Recorder(user.stream);

    // Act
    user.mutate((user) => user.name = 'Léa');
    await Recorder.flush();

    // Assert
    expect(identical(user.value, first), isTrue);
    expect(recorder.values, hasLength(2));
    expect(recorder.values.last.name, 'Léa');
  });

  test('setting the same instance again emits nothing', () async {
    // Arrange
    final user = ObservableObject(
      value: _User(name: 'Ana', email: 'a@b.c'),
    );
    final recorder = Recorder(user.stream);

    // Act
    user.value = user.value;
    await Recorder.flush();

    // Assert
    expect(recorder.values, hasLength(1));
  });

  test('select follows one field and skips the changes of the others', () async {
    // Arrange
    final user = ObservableObject(
      value: _User(name: 'Ana', email: 'a@b.c'),
    );
    final name = user.select((user) => user.name);
    final recorder = Recorder(name.stream);

    // Act
    user.mutate((user) => user.email = 'x@y.z');
    await Recorder.flush();
    user.mutate((user) => user.name = 'Léa');
    await Recorder.flush();

    // Assert
    expect(recorder.values, ['Ana', 'Léa']);
  });
}
