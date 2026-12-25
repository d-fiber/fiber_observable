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

import 'package:fiber_observable/src/core/observable.dart';
import 'package:fiber_observable/src/derived/changes_of.dart';
import 'package:fiber_observable/src/derived/observable_derived.dart';
import 'package:rxdart/rxdart.dart';

/// One value computed from several observables, kept up to date and
/// read-only: an [ObservableDerived].
///
/// It catches up with a change of a source at the next microtask, like
/// every listener: right after `cart.add(item)`, `canCheckout.value` still
/// gives the value of before. When one source also feeds another, such as
/// a source and its own `map`, a listener may briefly see the new value of
/// one with the old value of the other. For a value read now and always
/// consistent, use `select` on one observable or a `ComputedObservable`.
///
/// Use it when something depends on more than one state, for example a
/// checkout button that is enabled only when the cart has items, the device
/// is online and the user is logged in:
///
/// ```dart
/// final canCheckout = Combined.of3(
///   a: cart,
///   b: isOnline,
///   c: isLoggedIn,
///   combine: (a, b, c) => a.isNotEmpty && b && c,
/// );
///
/// canCheckout.value;
/// canCheckout.stream.listen(showCheckoutButton);
/// ```
///
/// For two observables, `isOnline.combineWith(other: isLoggedIn, combine: ...)`
/// reads better.
// ignore: avoid_classes_with_only_static_members
abstract final class Combined {
  /// The value [combine] makes of 2 observables, updated when any of them
  /// changes.
  static ObservableDerived<R> of2<A, B, R>({
    required Observable<A> a,
    required Observable<B> b,
    required R Function(A a, B b) combine,
  }) => ObservableDerived<R>.fromStream(
    source: Rx.combineLatest2(_valuesOf(a), _valuesOf(b), combine).skip(1),
    initial: combine(a.value, b.value),
  );

  /// The value [combine] makes of 3 observables, updated when any of them
  /// changes.
  static ObservableDerived<R> of3<A, B, C, R>({
    required Observable<A> a,
    required Observable<B> b,
    required Observable<C> c,
    required R Function(A a, B b, C c) combine,
  }) => ObservableDerived<R>.fromStream(
    source: Rx.combineLatest3(_valuesOf(a), _valuesOf(b), _valuesOf(c), combine).skip(1),
    initial: combine(a.value, b.value, c.value),
  );

  /// The value [combine] makes of 4 observables, updated when any of them
  /// changes.
  static ObservableDerived<R> of4<A, B, C, D, R>({
    required Observable<A> a,
    required Observable<B> b,
    required Observable<C> c,
    required Observable<D> d,
    required R Function(A a, B b, C c, D d) combine,
  }) => ObservableDerived<R>.fromStream(
    source: Rx.combineLatest4(_valuesOf(a), _valuesOf(b), _valuesOf(c), _valuesOf(d), combine).skip(1),
    initial: combine(a.value, b.value, c.value, d.value),
  );

  /// The value [combine] makes of 5 observables, updated when any of them
  /// changes.
  static ObservableDerived<R> of5<A, B, C, D, E, R>({
    required Observable<A> a,
    required Observable<B> b,
    required Observable<C> c,
    required Observable<D> d,
    required Observable<E> e,
    required R Function(A a, B b, C c, D d, E e) combine,
  }) => ObservableDerived<R>.fromStream(
    source: Rx.combineLatest5(_valuesOf(a), _valuesOf(b), _valuesOf(c), _valuesOf(d), _valuesOf(e), combine).skip(1),
    initial: combine(a.value, b.value, c.value, d.value, e.value),
  );

  /// The value [combine] makes of 6 observables, updated when any of them
  /// changes.
  static ObservableDerived<R> of6<A, B, C, D, E, F, R>({
    required Observable<A> a,
    required Observable<B> b,
    required Observable<C> c,
    required Observable<D> d,
    required Observable<E> e,
    required Observable<F> f,
    required R Function(A a, B b, C c, D d, E e, F f) combine,
  }) => ObservableDerived<R>.fromStream(
    source: Rx.combineLatest6(
      _valuesOf(a),
      _valuesOf(b),
      _valuesOf(c),
      _valuesOf(d),
      _valuesOf(e),
      _valuesOf(f),
      combine,
    ).skip(1),
    initial: combine(a.value, b.value, c.value, d.value, e.value, f.value),
  );

  /// The value [combine] makes of 7 observables, updated when any of them
  /// changes.
  static ObservableDerived<R> of7<A, B, C, D, E, F, G, R>({
    required Observable<A> a,
    required Observable<B> b,
    required Observable<C> c,
    required Observable<D> d,
    required Observable<E> e,
    required Observable<F> f,
    required Observable<G> g,
    required R Function(A a, B b, C c, D d, E e, F f, G g) combine,
  }) => ObservableDerived<R>.fromStream(
    source: Rx.combineLatest7(
      _valuesOf(a),
      _valuesOf(b),
      _valuesOf(c),
      _valuesOf(d),
      _valuesOf(e),
      _valuesOf(f),
      _valuesOf(g),
      combine,
    ).skip(1),
    initial: combine(a.value, b.value, c.value, d.value, e.value, f.value, g.value),
  );

  /// The value [combine] makes of 8 observables, updated when any of them
  /// changes.
  static ObservableDerived<R> of8<A, B, C, D, E, F, G, H, R>({
    required Observable<A> a,
    required Observable<B> b,
    required Observable<C> c,
    required Observable<D> d,
    required Observable<E> e,
    required Observable<F> f,
    required Observable<G> g,
    required Observable<H> h,
    required R Function(A a, B b, C c, D d, E e, F f, G g, H h) combine,
  }) => ObservableDerived<R>.fromStream(
    source: Rx.combineLatest8(
      _valuesOf(a),
      _valuesOf(b),
      _valuesOf(c),
      _valuesOf(d),
      _valuesOf(e),
      _valuesOf(f),
      _valuesOf(g),
      _valuesOf(h),
      combine,
    ).skip(1),
    initial: combine(a.value, b.value, c.value, d.value, e.value, f.value, g.value, h.value),
  );

  /// The value [combine] makes of 9 observables, updated when any of them
  /// changes.
  static ObservableDerived<R> of9<A, B, C, D, E, F, G, H, I, R>({
    required Observable<A> a,
    required Observable<B> b,
    required Observable<C> c,
    required Observable<D> d,
    required Observable<E> e,
    required Observable<F> f,
    required Observable<G> g,
    required Observable<H> h,
    required Observable<I> i,
    required R Function(A a, B b, C c, D d, E e, F f, G g, H h, I i) combine,
  }) => ObservableDerived<R>.fromStream(
    source: Rx.combineLatest9(
      _valuesOf(a),
      _valuesOf(b),
      _valuesOf(c),
      _valuesOf(d),
      _valuesOf(e),
      _valuesOf(f),
      _valuesOf(g),
      _valuesOf(h),
      _valuesOf(i),
      combine,
    ).skip(1),
    initial: combine(a.value, b.value, c.value, d.value, e.value, f.value, g.value, h.value, i.value),
  );

  /// The value [combine] makes of a list of observables whose length is
  /// known only at run time, updated when any of them changes.
  ///
  /// ```dart
  /// final allDone = Combined.ofList(
  ///   sources: steps,
  ///   combine: (states) => states.every((isDone) => isDone),
  /// );
  /// ```
  static ObservableDerived<R> ofList<T, R>({
    required List<Observable<T>> sources,
    required R Function(List<T> values) combine,
  }) => ObservableDerived<R>.fromStream(
    source: Rx.combineLatestList([for (final source in sources) _valuesOf(source)]).skip(1).map(combine),
    initial: combine([for (final source in sources) source.value]),
  );

  /// The value [source] holds now, then each change of it, so that the
  /// combination emits at once, then on each change of any source, even
  /// for a stream given to `Observable()` that does not replay its value.
  static Stream<T> _valuesOf<T>(Observable<T> source) => changesOf(source).startWith(source.value);
}
