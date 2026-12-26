## 4.0.1

### Fixes

* `dispose()` of an `Initializable` completes when it is called outside the zone that ran the setup, such as from the tear-down of a widget test whose body ran in a fake async zone, where it used to hang. A second `initialize()` returns at once in that case too. Nothing awaits a setup or a teardown that has already ended anymore, and every rule of the lifecycle stays the same.

## 4.0.0

### Breaking changes

* `ObservableMap.key(key)` replaces `ObservableMap.watch(key)`: it gives the same `ObservableDerived<V?>`, read with `value` and followed with `stream`, under the name of the selector it is: `prices.key('eur').stream`.
* Two NaN are the same value everywhere: `ObservableList`, `ObservableMap` and `ObservableSet` no longer tell their listeners when they are set again to the same items holding NaN, and the default `same` of `ComputedObservable` no longer emits a NaN read again on the web, as it already did not on the VM. `ObservableValue` already behaved this way.

| Removed | Replacement |
|---|---|
| `ObservableMap.watch(key)` | `ObservableMap.key(key)` |

### Features

* Adds the `Initializable` mixin, the setup lifecycle of a class built cheaply then set up by `initialize`: `isInitialized` as an `Observable<bool>`, `initializing(setup)` that runs one setup at a time (a second call shares the running one, a call after it completed returns at once, a call after it failed tries again), `checkInitialized()` for the members that need the setup, and `disposing(teardown)` that waits for a running setup, does nothing when there is nothing to tear down, and allows a new `initialize` after it.
* Adds `NotInitializedError(name:, remedy:)`, the `Error` that `checkInitialized()` throws with the name of the class. Its message reads `<name> is not initialized: <remedy>.`, and the remedy is `await initialize() first` unless one is given: a static facade or an extension type passes its own name, `NotInitializedError(name: 'Database')`, and a released lease its own remedy.

### Dependencies

* Requires `fiber_parity` 3.0.0 or later, its latest version. `select` compares its parts as before.
* Requires Dart 3.13 or later, as `fiber_parity` 3.0.0 does.

### Documentation

* `ObservableDerived`, `map`, `combineWith` and `Combined` say that their `value` catches up at the next microtask after a change, and that a source feeding another may be seen half changed; `select` and `ComputedObservable` read a value now.
* `ObservableValue.isDistinct` says that `0.0` and `-0.0` are the same value, as with `==`.
* `ComputedObservable.stream` says that a change told in the same turn as the end of the changes is not read.

### Migration

* Run `dart fix --apply`: it replaces each `map.watch(key)` with `map.key(key)`, also in a file that reaches `ObservableMap` through a package that exports this one. By hand, the change reads:

  ```dart
  final euro = prices.key('eur');
  euro.stream.listen(show);
  ```

## 3.0.4

* Requires `fiber_parity` 2.0.0 or later, its latest version. `select` now sees a change of the values kept under a NaN key, sees an `int` past 2^53 and the nearest `double` as two parts on the VM, and compares parts nested a hundred thousand levels deep without a `StackOverflowError`.

## 3.0.3

* The `setTrue()` and `setFalse()` fix no longer looks through `package:fiber_app/fiber_app.dart`, which fiber_app 7 removed. It runs through `package:fiber_app/mobile.dart`, `desktop.dart` and `web.dart`.

## 3.0.2

* `dart fix --apply` also migrates `setTrue()` and `setFalse()` in an app on fiber_app 7, which reaches the boolean observables through `package:fiber_app/mobile.dart`, `desktop.dart` or `web.dart`. Apps still on `package:fiber_app/fiber_app.dart` keep the fix.

## 3.0.1

* `dart fix --apply` also migrates `setTrue()` and `setFalse()` in a file that reaches the boolean observables through a package that exports this one: `fiber_app`, `fiber_services`, `fiber_web_app`, `fiber_web_services`, `fiber_scribe_services` or `fiber_scribe_backend`. The fix of 3.0.0 only ran in a file that imports `package:fiber_observable/fiber_observable.dart` itself.

## 3.0.0

### Breaking changes

* `ObservableBoolean` and `ObservableBooleanOrNull` set their value with one method, `set(bool isTrue)`, in place of `setTrue()` and `setFalse()`, so a flag follows a condition in one call: `isOnline.set(response.isOk)`. `isTrue`, `isFalse`, `toggle` and `clear` stay as they were.

### Migration

* Run `dart fix --apply`: it replaces each `setTrue()` with `set(true)` and each `setFalse()` with `set(false)`. By hand, the change reads:

  ```dart
  isOpen.set(true); // was isOpen.setTrue()
  isOpen.set(false); // was isOpen.setFalse()
  ```

## 2.2.0

* Adds `select` to every observable: the part a function picks of the value, read now and followed only while someone listens, so there is nothing to close. The part is compared by content, as `Parity` compares.
* Adds `orEmpty` to an observable of `String?`, `orZero` to one of `int?` or `double?`, and `whereNotNull()`, the stream of the values that are not `null`.
* Depends on `fiber_parity` 1.0.1.

## 2.1.0

* `Observable.constant(value)` is an observable of a value that never changes, whose stream ends at once with no value: for a fake service of a test, or a value the app does not let change yet.

## 2.0.0

* **Breaking:** renames `MutableObservable.toObservable()` to `observable()`. Migrate by replacing each `.toObservable()` with `.observable()`:

  ```dart
  Observable<List<Job>> get jobs => _jobs.observable();
  ```

## 1.0.1

* Requires `collection` 1.19.1 and `meta` 1.19.0 or later, their latest versions.

## 1.0.0

* Adds `Observable<T>`, a read-only value with `value` and `stream`, built with `Observable(value:, stream:)` for a value held elsewhere, or from any observable with `toObservable()`.
* Adds `MutableObservable<T>`, the base of every observable, with `initial`, `reset()`, `toObservable()`, `close()` and `isClosed`.
* Adds the typed values `ObservableBoolean`, `ObservableString`, `ObservableInt`, `ObservableDouble`, `ObservableNum`, `ObservableEnum<T>` and `ObservableObject<T>`, replaced whole with `value =` or `update`, told again with `refresh`, and with the methods of their type: `toggle`, `append`, `increment`, `next`, `mutate`, `select`...
* Adds `ObservableBooleanOrNull`, `ObservableStringOrNull`, `ObservableIntOrNull`, `ObservableDoubleOrNull`, `ObservableNumOrNull`, `ObservableEnumOrNull<T>` and `ObservableObjectOrNull<T>`, `null` by default, with `isSet`, `isNull`, `valueOr` and `clear`. The methods of their counterpart do nothing while the value is `null`.
* Adds `ObservableList<E>`, `ObservableMap<K, V>` and `ObservableSet<E>`, unmodifiable collections changed item by item, with `modify` to group several changes and `where`, `mapItems` and `watch` to follow a part.
* Adds `ObservableDerived<T>`, the read-only value that `map`, `combineWith`, `Combined.of2` to `of9`, `Combined.ofList`, `select` and `watch` return, and `ObservableDerived.fromStream` to follow a stream.
* Adds `ComputedObservable<T>`, a value read where it lives, such as a database, and read again once per burst of changes.
* Adds `ObservableError` and its cases, thrown on a misuse: `ObservableClosedError`, `ObservableReentrantChangeError`, `ObservableInvalidBoundsError`, `ObservableNotANumberError`, `ObservableInvalidValuesError` and `ObservableUnlistedValueError`.
* Skips a value equal to the value now, unless the observable is created with `isDistinct: false`, and keeps a number between its `min` and `max`.
* Names every boolean with `is` in the affirmative: `isDistinct:` of the observables.
