# fiber_observable

[![pub package](https://img.shields.io/pub/v/fiber_observable.svg)](https://pub.dev/packages/fiber_observable)
[![CI](https://github.com/d-fiber/fiber_observable/actions/workflows/ci.yml/badge.svg)](https://github.com/d-fiber/fiber_observable/actions/workflows/ci.yml)

A value you read now and follow after, changed through methods that say what you mean.

An observable holds a `value` and the `stream` of its changes, and a change that leaves the value as it was reaches no listener. It is pure Dart and works in any package, with or without Flutter. Listeners hear about a change at the next microtask, and the items of a collection must be immutable for their changes to be seen.

## Installation

```sh
dart pub add fiber_observable
```

## Usage

```dart
import 'package:fiber_observable/fiber_observable.dart';

final class CartService {
  final ObservableList<CartLine> _lines = ObservableList();

  Observable<List<CartLine>> get lines => _lines.toObservable();

  void add(CartLine line) => _lines.add(line);
}
```

A screen reads `cart.lines.value` to build its first frame and listens to `cart.lines.stream` for the rest. See [`example/bin/main.dart`](https://github.com/d-fiber/fiber_observable/blob/main/example/bin/main.dart) for every kind of observable in one program.

The changes are in [CHANGELOG.md](https://github.com/d-fiber/fiber_observable/blob/main/CHANGELOG.md).
