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

/// State that a screen reads now and follows after, changed through plain
/// methods.
///
/// A service keeps its state in an observable: a value, a list, a map, a
/// set. A screen reads `value` to build its first frame and listens to
/// `stream` to rebuild after each change. Changes are written as they
/// read, `jobs.add(job)` or `isOnline.set(true)`, and a change that
/// leaves the state as it was reaches no listener:
///
/// ```dart
/// final jobs = ObservableList<Job>();
/// jobs.add(job);
/// jobs.stream.listen(render);
/// final urgent = jobs.where((job) => job.isUrgent);
/// ```
library;

export 'package:fiber_observable/src/collections/observable_collection.dart';
export 'package:fiber_observable/src/collections/observable_list.dart';
export 'package:fiber_observable/src/collections/observable_map.dart';
export 'package:fiber_observable/src/collections/observable_set.dart';
export 'package:fiber_observable/src/computed/computed_observable.dart';
export 'package:fiber_observable/src/computed/observable_equality.dart';
export 'package:fiber_observable/src/core/mutable_observable.dart';
export 'package:fiber_observable/src/core/observable.dart';
export 'package:fiber_observable/src/derived/combined.dart';
export 'package:fiber_observable/src/derived/observable_derive.dart';
export 'package:fiber_observable/src/derived/observable_derived.dart';
export 'package:fiber_observable/src/derived/observable_select.dart';
export 'package:fiber_observable/src/errors/observable_error.dart';
export 'package:fiber_observable/src/lifecycle/initializable.dart';
export 'package:fiber_observable/src/lifecycle/not_initialized_error.dart';
export 'package:fiber_observable/src/values/numbers/observable_bounded.dart';
export 'package:fiber_observable/src/values/numbers/observable_bounded_or_null.dart';
export 'package:fiber_observable/src/values/numbers/observable_double.dart';
export 'package:fiber_observable/src/values/numbers/observable_double_or_null.dart';
export 'package:fiber_observable/src/values/numbers/observable_int.dart';
export 'package:fiber_observable/src/values/numbers/observable_int_or_null.dart';
export 'package:fiber_observable/src/values/numbers/observable_num.dart';
export 'package:fiber_observable/src/values/numbers/observable_num_or_null.dart';
export 'package:fiber_observable/src/values/observable_boolean.dart';
export 'package:fiber_observable/src/values/observable_boolean_or_null.dart';
export 'package:fiber_observable/src/values/observable_enum.dart';
export 'package:fiber_observable/src/values/observable_enum_or_null.dart';
export 'package:fiber_observable/src/values/observable_object.dart';
export 'package:fiber_observable/src/values/observable_object_or_null.dart';
export 'package:fiber_observable/src/values/observable_string.dart';
export 'package:fiber_observable/src/values/observable_string_or_null.dart';
