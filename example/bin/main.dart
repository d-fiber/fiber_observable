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

import 'dart:io';

import 'package:observable_example/observable_example.dart';

Future<void> main() async {
  final showcase = Showcase();
  showcase.greeting.stream.listen(stdout.writeln);
  showcase.summary.stream.listen(stdout.writeln);
  await _settle();

  showcase
    ..elapsed.value = const Duration(seconds: 3)
    ..isOn.toggle()
    ..count.increment(20)
    ..volume.value = 0.8
    ..amount.increment(2.5)
    ..name.append('Ana')
    ..size.next()
    ..isAccepted.toggle()
    ..isAccepted.set(true)
    ..rating.increment()
    ..rating.value = 9
    ..temperature.value = 21.5
    ..discount.value = -3
    ..selected.value = 'first'
    ..pickedSize.next()
    ..pickedSize.value = Size.small
    ..lastSync.value = DateTime.utc(2026, 12, 8)
    ..log.mutate((log) => log.write('started'))
    ..items.addAll(['first', 'second'])
    ..tags.toggle('new')
    ..scores['Ana'] = 3;
  await _settle();

  stdout
    ..writeln('elapsed: ${showcase.elapsed.value}, on: ${showcase.isOn.value}')
    ..writeln('count: ${showcase.count.value} (at most 10)')
    ..writeln('volume: ${showcase.volume.value}, amount: ${showcase.amount.value}')
    ..writeln('selected: ${showcase.selected.value}, log: ${showcase.log.value}')
    ..writeln('accepted: ${showcase.isAccepted.value}')
    ..writeln('rating: ${showcase.rating.value} (at most 5)')
    ..writeln(
      'temperature: ${showcase.temperature.value}, '
      'discount: ${showcase.discount.value} (never below 0)',
    )
    ..writeln(
      'picked size: ${showcase.pickedSize.value?.name}, '
      'last sync: ${showcase.lastSync.value}',
    )
    ..writeln('tags: ${showcase.tags.value}, scores: ${showcase.scores.value}');
  await showcase.close();

  final scoreboard = Scoreboard();
  stdout.writeln('scoreboard initialized: ${scoreboard.isInitialized.value}');
  await scoreboard.initialize({'Ana': 3});
  final ana = scoreboard.score('Ana');
  ana.stream.listen((score) => stdout.writeln('Ana: $score'));
  scoreboard.add(player: 'Ana', points: 2);
  await _settle();
  await ana.close();
  await scoreboard.dispose();
  stdout.writeln('scoreboard initialized: ${scoreboard.isInitialized.value}');
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);
