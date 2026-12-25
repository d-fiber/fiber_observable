<h1 align="center">fiber_observable</h1>

<p align="center">
  <strong>A value you read now and follow after, changed through methods that say what you mean.</strong>
</p>

<p align="center">
  <a href="https://pub.dev/packages/fiber_observable"><img src="https://img.shields.io/pub/v/fiber_observable.svg" alt="pub version"></a>
  <a href="https://github.com/d-fiber/fiber_observable/actions/workflows/ci.yml"><img src="https://github.com/d-fiber/fiber_observable/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="https://pub.dev/packages/fiber_observable/score"><img src="https://img.shields.io/pub/points/fiber_observable" alt="pub points"></a>
  <a href="https://github.com/d-fiber/fiber_observable/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-proprietary-lightgrey.svg" alt="License"></a>
</p>

<p align="center">
  <a href="https://pub.dev/documentation/fiber_observable/latest/">API reference</a> |
  <a href="https://github.com/d-fiber/fiber_observable/blob/main/example/bin/main.dart">Example</a> |
  <a href="https://github.com/d-fiber/fiber_observable/blob/main/CHANGELOG.md">Changelog</a>
</p>

An observable holds a `value` and the `stream` of its changes. A screen reads the value to build its first frame and listens to the stream for the rest. It is pure Dart and works in any package, with or without Flutter.

## Features

- **Changes that read as intent.** `jobs.add(job)`, `isOnline.set(true)`, `count.increment()`: each type has the methods of its kind, and nullable twins with `isSet`, `valueOr` and `clear`.
- **Quiet when nothing changed.** A change that leaves the value as it was reaches no listener, and a number stays between its `min` and `max`.
- **Collections item by item.** `ObservableList`, `ObservableMap` and `ObservableSet` are unmodifiable from the outside, group several changes with `modify`, and follow a part with `where`, or one entry of a map with `key`.
- **Derived values.** `select`, `orEmpty` and `orZero` follow a part of a value only while someone listens; `map`, `combineWith` and `Combined.of2` to `of9` build read-only values that follow their sources until closed, and `ComputedObservable` reads a value where it lives, once per burst of changes.
- **A setup lifecycle.** A class that mixes in `Initializable` gets `isInitialized`, an `Observable<bool>`, one setup shared by concurrent `initialize` calls, a `NotInitializedError` for a member called too early, and a `dispose` after which it can be set up again.
- **Read-only by contract.** `observable()` hands out an `Observable<T>` that can be read and followed, never changed.

## Installation

```sh
dart pub add fiber_observable
```

## Quick start

```dart
import 'package:fiber_observable/fiber_observable.dart';

final class CartService {
  final ObservableList<String> _items = ObservableList();

  Observable<List<String>> get items => _items.observable();

  void add(String item) => _items.add(item);
}

Future<void> main() async {
  final cart = CartService();
  print(cart.items.value); // []
  cart.items.stream.listen(print); // [], then [Coffee]
  cart.add('Coffee');
  await Future<void>.delayed(Duration.zero);
}
```

Listeners hear about a change at the next microtask, and the items of a collection must be immutable for their changes to be seen.

## Documentation

- [API reference](https://pub.dev/documentation/fiber_observable/latest/) for every observable, its methods and its errors.
- [Example](https://github.com/d-fiber/fiber_observable/blob/main/example/bin/main.dart) for every kind of observable in one program.
- [Changelog](https://github.com/d-fiber/fiber_observable/blob/main/CHANGELOG.md) for the changes of each version.

## License

Copyright (C) 2026 Fiber. All rights reserved. The terms are in [LICENSE](https://github.com/d-fiber/fiber_observable/blob/main/LICENSE).
