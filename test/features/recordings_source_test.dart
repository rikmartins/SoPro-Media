import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_app/app/providers.dart';
import 'package:iptv_app/core/database/app_database.dart';
import 'package:iptv_app/data/local/models/live_channel.dart';
import 'package:iptv_app/data/local/models/media_category.dart';
import 'package:iptv_app/data/remote/xtream/xtream_source_client.dart';
import 'package:iptv_app/data/sources/credentials.dart';
import 'package:iptv_app/features/catalog/category_providers.dart';
import 'package:iptv_app/features/recordings/recordings_providers.dart';
import 'package:isar_community/isar.dart';

// Isar nativo a sério e um painel Xtream falso em localhost. Como nos outros
// testes com Isar, sem o libisar.dll do build Windows salta.
final _isarLibrary = File('build/windows/x64/runner/Release/libisar.dll')
    .absolute
    .path;
final _skip = !Platform.isWindows || !File(_isarLibrary).existsSync()
    ? 'precisa do libisar.dll de um flutter build windows'
    : null;

LiveChannel _channel(int id, int category, int order, {int days = 0}) =>
    LiveChannel()
      ..id = id
      ..categoryId = category
      ..name = 'Canal $id'
      ..sortIndex = order
      ..hasCatchup = days > 0
      ..catchupDays = days;

void main() {
  late Directory dir;
  late Isar isar;

  setUpAll(() async {
    if (_skip != null) return;
    await Isar.initializeIsarCore(libraries: {Abi.windowsX64: _isarLibrary});
  });

  setUp(() async {
    if (_skip != null) return;
    dir = await Directory.systemTemp.createTemp('recordings_test');
    isar = await AppDatabase.openInstance(dir.path, name: 'recordings_test');
    await isar.writeTxn(
      () => isar.liveChannels.putAll([
        _channel(10, 1, 2, days: 3),
        _channel(11, 1, 0),
        _channel(20, 2, 1, days: 7),
        _channel(30, 3, 3, days: 1),
      ]),
    );
  });

  tearDown(() async {
    if (_skip != null) return;
    await isar.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  });

  test(skip: _skip, 'só os canais gravados, sem os grupos ocultos', () {
    final container = ProviderContainer(
      overrides: [isarProvider.overrideWithValue(isar)],
    );
    addTearDown(container.dispose);
    List<int> ids([int? category]) =>
        container.read(recordingChannelIdsProvider(category));

    expect(ids(), [20, 10, 30]);
    expect(ids(1), [10]);

    container
        .read(hiddenCategoriesProvider(CategoryType.live).notifier)
        .setHidden(2, hidden: true);
    expect(ids(), [10, 30]);
  });

  test(skip: _skip, 'pede o guia do canal ao painel', () async {
    final start = DateTime.now().subtract(const Duration(hours: 5));
    final requests = <Uri>[];
    var listings = <Map<String, Object>>[
      {
        'title': base64.encode(utf8.encode('Telejornal')),
        'start_timestamp': '${start.millisecondsSinceEpoch ~/ 1000}',
        'stop_timestamp': '${start.millisecondsSinceEpoch ~/ 1000 + 3600}',
        'has_archive': 1,
      },
    ];
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) {
      requests.add(request.uri);
      request.response
        ..write(jsonEncode({'epg_listings': listings}))
        ..close();
    });

    final client = XtreamSourceClient(
      XtreamCredentials(
        serverUrl: 'http://127.0.0.1:${server.port}',
        username: 'u',
        password: 'p',
      ),
      isar,
    );

    final recorded = await client.recordings(10);
    expect(recorded.map((p) => p.title), ['Telejornal']);
    expect(requests.single.queryParameters['action'], 'get_simple_data_table');
    expect(requests.single.queryParameters['stream_id'], '10');

    final playback = await client.catchup(10, recorded.single);
    expect(playback!.url, contains('/timeshift/u/p/60/'));
    expect(playback.url, endsWith('/10.ts'));

    // Painel sem guia: blocos de uma hora, em todos os dias que grava.
    listings = [];
    expect((await client.recordings(10)).length, 3 * 24 - 1);

    // Canal sem gravação: nem se pergunta ao painel.
    requests.clear();
    expect(await client.recordings(11), isEmpty);
    expect(requests, isEmpty);
  });
}
