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
import 'package:observable_example/src/size.dart';

final class Showcase {
  final ObservableObject<Duration> elapsed = ObservableObject(value: Duration.zero);

  final ObservableBoolean isOn = ObservableBoolean();

  final ObservableInt count = ObservableInt(value: 0, min: 0, max: 10);

  final ObservableDouble volume = ObservableDouble(value: 0.5, min: 0, max: 1);

  final ObservableNum amount = ObservableNum(value: 0, min: 0);

  final ObservableString name = ObservableString();

  final ObservableEnum<Size> size = ObservableEnum(value: Size.medium, values: Size.values);

  final ObservableBooleanOrNull isAccepted = ObservableBooleanOrNull();

  final ObservableIntOrNull rating = ObservableIntOrNull(min: 1, max: 5);

  final ObservableDoubleOrNull temperature = ObservableDoubleOrNull(min: -50, max: 60);

  final ObservableNumOrNull discount = ObservableNumOrNull(min: 0);

  final ObservableStringOrNull selected = ObservableStringOrNull();

  final ObservableEnumOrNull<Size> pickedSize = ObservableEnumOrNull(values: Size.values);

  final ObservableObjectOrNull<DateTime> lastSync = ObservableObjectOrNull();

  final ObservableObject<StringBuffer> log = ObservableObject(value: StringBuffer());

  final ObservableList<String> items = ObservableList();

  final ObservableSet<String> tags = ObservableSet();

  final ObservableMap<String, int> scores = ObservableMap();

  late final ObservableDerived<String> greeting = name.map((name) => name.isEmpty ? 'Hello' : 'Hello, $name');

  late final ObservableDerived<String> summary = Combined.of3(
    a: count,
    b: size,
    c: items,
    combine: (a, b, c) => 'count: $a, size: ${b.name}, items: ${c.length}',
  );

  Future<void> close() => Future.wait<void>([
    greeting.close(),
    summary.close(),
    elapsed.close(),
    isOn.close(),
    count.close(),
    volume.close(),
    amount.close(),
    name.close(),
    size.close(),
    isAccepted.close(),
    rating.close(),
    temperature.close(),
    discount.close(),
    selected.close(),
    pickedSize.close(),
    lastSync.close(),
    log.close(),
    items.close(),
    tags.close(),
    scores.close(),
  ]);
}
