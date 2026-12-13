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

  _User(this.name);
}

void main() {
  test('an object or null starts on null', () {
    // Arrange
    final user = ObservableObjectOrNull<_User>();

    // Act
    final value = user.value;

    // Assert
    expect(value, isNull);
    expect(user.isSet, isFalse);
    expect(user.valueOr(_User('guest')).name, 'guest');
  });

  test('mutate does nothing while the value is null', () async {
    // Arrange
    final user = ObservableObjectOrNull<_User>();
    final recorder = Recorder(user.stream);
    var calls = 0;

    // Act
    user.mutate((user) => calls++);
    await Recorder.flush();

    // Assert
    expect(calls, 0);
    expect(recorder.values, [null]);
  });

  test('mutate changes the object in place and emits it again', () async {
    // Arrange
    final ana = _User('Ana');
    final user = ObservableObjectOrNull(value: ana);
    final recorder = Recorder(user.stream);

    // Act
    user.mutate((user) => user.name = 'Léa');
    await Recorder.flush();

    // Assert
    expect(recorder.values, [ana, ana]);
    expect(user.value?.name, 'Léa');
  });

  test('select gives the part, null while there is no object', () async {
    // Arrange
    final user = ObservableObjectOrNull<String>();
    final length = user.select((name) => name.length);

    // Act
    final before = length.value;
    user.value = 'Ana';
    await Recorder.flush();

    // Assert
    expect(before, isNull);
    expect(length.value, 3);
  });

  test('clear sets null and emits once', () async {
    // Arrange
    final selected = ObservableObjectOrNull<String>(value: 'job');
    final recorder = Recorder(selected.stream);

    // Act
    selected
      ..clear()
      ..clear();
    await Recorder.flush();

    // Assert
    expect(recorder.values, ['job', null]);
  });
}
