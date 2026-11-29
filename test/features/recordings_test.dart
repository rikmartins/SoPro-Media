import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_app/data/local/models/epg_programme.dart';
import 'package:iptv_app/data/local/models/live_channel.dart';
import 'package:iptv_app/data/remote/xtream/recording_slots.dart';
import 'package:iptv_app/data/remote/xtream/xtream_mappers.dart';
import 'package:iptv_app/features/recordings/channel_recordings_screen.dart';
import 'package:iptv_app/features/recordings/recordings_providers.dart';

final _now = DateTime(2026, 11, 29, 21, 30);

Map<String, dynamic> _listing(
  String title,
  DateTime start, {
  int? hasArchive = 1,
}) {
  String seconds(DateTime t) => '${t.millisecondsSinceEpoch ~/ 1000}';
  return {
    'title': base64.encode(utf8.encode(title)),
    'description': base64.encode(utf8.encode('Sobre $title')),
    'start_timestamp': seconds(start),
    'stop_timestamp': seconds(start.add(const Duration(hours: 1))),
    'has_archive': ?hasArchive,
  };
}

EpgProgramme _programme(String title, DateTime start) => EpgProgramme()
  ..channelKey = 0
  ..start = start
  ..stop = start.add(const Duration(hours: 1))
  ..title = title;

void main() {
  test('só ficam os programas acabados e gravados, os recentes primeiro', () {
    final recorded = mapArchiveListings(
      {
        'epg_listings': [
          _listing('Antigo', DateTime(2026, 11, 27, 20)),
          _listing('Notícias à noite', DateTime(2026, 11, 29, 20)),
          _listing('Ainda a dar', DateTime(2026, 11, 29, 21)),
          _listing('Sem gravação', DateTime(2026, 11, 29, 18), hasArchive: 0),
          // Painel sem `has_archive`: decide o número de dias.
          _listing('Dentro', DateTime(2026, 11, 28, 10), hasArchive: null),
          _listing('Fora', DateTime(2026, 11, 20, 10), hasArchive: null),
        ],
      },
      now: _now,
      days: 3,
    );

    expect(recorded.map((p) => p.title), [
      'Notícias à noite',
      'Dentro',
      'Antigo',
    ]);
    expect(recorded.first.description, 'Sobre Notícias à noite');
    expect(recorded.first.start, DateTime(2026, 11, 29, 20));
  });

  test('um título que não vem em base64 fica como está', () {
    final listing = _listing('x', DateTime(2026, 11, 29, 10))
      ..['title'] = 'Jornal da Tarde';
    final recorded = mapArchiveListings(
      {
        'epg_listings': [listing],
      },
      now: _now,
      days: 1,
    );
    expect(recorded.single.title, 'Jornal da Tarde');
  });

  test('sem guia há um bloco por cada hora completa', () {
    final slots = hourlySlots(now: _now, days: 1);
    expect(slots.length, 23);
    expect(slots.first.start, DateTime(2026, 11, 29, 20));
    expect(slots.first.stop, DateTime(2026, 11, 29, 21));
    expect(slots.first.title, 'Emissão das 20:00');
  });

  testWidgets('as gravações aparecem por dia', (tester) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1, 20);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          channelRecordingsProvider.overrideWith(
            (ref, id) async => [
              _programme('De hoje', today),
              _programme('De ontem', yesterday),
            ],
          ),
        ],
        child: MaterialApp(
          home: ChannelRecordingsScreen(
            channel: LiveChannel()
              ..id = 1
              ..name = 'Canal 1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hoje'), findsOneWidget);
    expect(find.text('De hoje'), findsOneWidget);
    expect(find.text('De ontem'), findsNothing);

    await tester.tap(find.text('Ontem'));
    await tester.pumpAndSettle();
    expect(find.text('De ontem'), findsOneWidget);
    expect(find.text('De hoje'), findsNothing);
  });
}
