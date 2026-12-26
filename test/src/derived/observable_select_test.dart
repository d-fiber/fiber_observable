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

import 'package:fiber_observable/fiber_observable.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:test/test.dart';

import '../../support/recorder.dart';

final class _Task with Parity {
  final String title;

  const _Task(this.title);

  @override
  void props(ParityProps props) => props.value(name: 'title', value: title);
}

void main() {
  group('select', () {
    test('reads the part of the value now, without any listener', () {
      // Arrange
      final count = ObservableInt(value: 1);
      final isBig = count.select((value) => value > 10);

      // Act
      count.value = 20;

      // Assert
      expect(isBig.value, isTrue);
    });

    test('starts with the part now, then tells each change of the part once', () async {
      // Arrange
      final count = ObservableInt(value: 1);
      final isBig = count.select((value) => value > 10);
      final recorder = Recorder(isBig.stream);

      // Act
      count.value = 2;
      await Recorder.flush();
      count.value = 20;
      await Recorder.flush();
      count.value = 30;
      await Recorder.flush();

      // Assert
      expect(recorder.values, [false, true]);
    });

    test('compares a list by its content', () async {
      // Arrange
      final words = ObservableList<String>(['a', 'bb']);
      final short = words.select((words) => words.where((word) => word.length < 2).toList());
      final recorder = Recorder(short.stream);

      // Act
      words.add('ccc');
      await Recorder.flush();
      words.add('d');
      await Recorder.flush();

      // Assert
      expect(recorder.values, [
        ['a'],
        ['a', 'd'],
      ]);
    });

    test('compares a Parity value by its fields', () async {
      // Arrange
      final title = ObservableString('Milk');
      final task = title.select((title) => _Task(title.trim()));
      final recorder = Recorder(task.stream);

      // Act
      title.value = 'Milk ';
      await Recorder.flush();

      // Assert
      expect(recorder.values, [const _Task('Milk')]);
    });

    test('sees NaN as the same part', () async {
      // Arrange
      final ratio = ObservableDouble(value: -1);
      final part = ratio.select((value) => value < 0 ? double.nan : value);
      final recorder = Recorder(part.stream);

      // Act
      ratio.value = -2;
      await Recorder.flush();

      // Assert
      expect(recorder.values, hasLength(1));
    });

    test('sees a change of the values kept under a NaN key', () async {
      // Arrange
      final count = ObservableInt(value: 1);
      final part = count.select((value) => {double.nan: value});
      final recorder = Recorder(part.stream);

      // Act
      count.value = 2;
      await Recorder.flush();

      // Assert
      expect(recorder.values.map((map) => map.values.single), [1, 2]);
    });

    test('sees an int past 2^53 and the double nearest to it as two parts', () async {
      // Arrange
      final exact = int.parse('9007199254740993');
      final isRounded = ObservableBoolean();
      final part = isRounded.select<num>((value) => value ? exact.toDouble() : exact);
      final recorder = Recorder(part.stream);

      // Act
      isRounded.set(true);
      await Recorder.flush();

      // Assert
      expect(recorder.values, hasLength(2));
    }, testOn: 'vm');

    test('compares parts nested a hundred thousand levels deep', () async {
      // Arrange
      final leaf = ObservableInt(value: 0);
      final part = leaf.select((value) {
        Object nested = value ~/ 2;
        for (var depth = 0; depth < 100000; depth++) {
          nested = [nested];
        }
        return nested;
      });
      final recorder = Recorder(part.stream);

      // Act
      leaf.value = 1;
      await Recorder.flush();
      leaf.value = 2;
      await Recorder.flush();

      // Assert
      expect(recorder.values, hasLength(2));
    });

    test('gives each listener its own following', () async {
      // Arrange
      final count = ObservableInt(value: 0);
      final isPositive = count.select((value) => value > 0);
      final first = Recorder(isPositive.stream);
      count.value = 1;
      await Recorder.flush();

      // Act
      final second = Recorder(isPositive.stream);
      await Recorder.flush();

      // Assert
      expect(first.values, [false, true]);
      expect(second.values, [true]);
    });

    test('stops following the source when the listener cancels', () async {
      // Arrange
      final controller = StreamController<int>.broadcast();
      addTearDown(controller.close);
      final source = Observable<int>(value: 0, stream: controller.stream);
      final recorder = Recorder(source.select((value) => value * 2).stream);
      await Recorder.flush();

      // Act
      final isFollowedBefore = controller.hasListener;
      await recorder.cancel();

      // Assert
      expect(isFollowedBefore, isTrue);
      expect(controller.hasListener, isFalse);
    });

    test('starts with the value now even when the source stream does not replay it', () async {
      // Arrange
      final controller = StreamController<int>.broadcast();
      addTearDown(controller.close);
      final source = Observable<int>(value: 3, stream: controller.stream);

      // Act
      final recorder = Recorder(source.select((value) => value * 2).stream);
      controller.add(4);
      await Recorder.flush();

      // Assert
      expect(recorder.values, [6, 8]);
    });

    test('tells an error of select and goes on with the next value', () async {
      // Arrange
      final count = ObservableInt(value: 1);
      final inverse = count.select((value) => value == 0 ? throw StateError('zero') : 10 ~/ value);
      final errors = <Object>[];
      final values = <int>[];
      final subscription = inverse.stream.listen(values.add, onError: errors.add);

      // Act
      count.value = 0;
      await Recorder.flush();
      count.value = 5;
      await Recorder.flush();
      await subscription.cancel();

      // Assert
      expect(values, [10, 2]);
      expect(errors.single, isA<StateError>());
    });

    test('passes on an error of the source', () async {
      // Arrange
      final controller = StreamController<int>.broadcast();
      addTearDown(controller.close);
      final source = Observable<int>(value: 1, stream: controller.stream);
      final errors = <Object>[];
      final subscription = source.select((value) => value).stream.listen(null, onError: errors.add);

      // Act
      controller.addError(StateError('lost'));
      await Recorder.flush();
      await subscription.cancel();

      // Assert
      expect(errors.single, isA<StateError>());
    });

    test('ends when the source ends', () async {
      // Arrange
      final count = ObservableInt(value: 0);
      final recorder = Recorder(count.select((value) => value).stream);

      // Act
      await count.close();
      await Recorder.flush();

      // Assert
      expect(recorder.isDone, isTrue);
    });

    test('leaves the select of ObservableObject as it was', () {
      // Arrange
      final task = ObservableObject<_Task>(value: const _Task('Milk'));

      // Act
      final title = task.select((task) => task.title);

      // Assert
      expect(title, isA<ObservableDerived<String>>());
    });
  });

  group('orEmpty and orZero', () {
    test('orEmpty gives an empty text while there is none', () async {
      // Arrange
      final name = ObservableStringOrNull();
      final recorder = Recorder(name.orEmpty.stream);

      // Act
      name.value = 'Ada';
      await Recorder.flush();

      // Assert
      expect(recorder.values, ['', 'Ada']);
    });

    test('orZero gives 0 for a whole number while there is none', () {
      // Arrange
      final unread = ObservableIntOrNull();

      // Act
      final count = unread.orZero.value;

      // Assert
      expect(count, 0);
    });

    test('orZero gives 0.0 for a decimal number while there is none', () {
      // Arrange
      final progress = ObservableDoubleOrNull(value: 0.5);

      // Act
      progress.clear();

      // Assert
      expect(progress.orZero.value, isA<double>().having((value) => value, 'value', 0.0));
    });
  });

  group('whereNotNull', () {
    test('starts with the value now and leaves out null', () async {
      // Arrange
      final name = ObservableStringOrNull('Ada');
      final recorder = Recorder(name.whereNotNull());

      // Act
      name.clear();
      await Recorder.flush();
      name.value = 'Grace';
      await Recorder.flush();

      // Assert
      expect(recorder.values, ['Ada', 'Grace']);
    });

    test('tells nothing while the value is null', () async {
      // Arrange
      final name = ObservableStringOrNull();

      // Act
      final recorder = Recorder(name.whereNotNull());
      await Recorder.flush();

      // Assert
      expect(recorder.values, isEmpty);
    });
  });
}
