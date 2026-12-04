import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_app/features/player/engines/vlc_session.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('sopro/vlc');
  const events = EventChannel('sopro/vlc/events/7');

  late List<MethodCall> calls;
  late MockStreamHandlerEventSink sink;

  setUp(() {
    calls = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return call.method == 'create' ? 7 : null;
    });
    messenger.setMockStreamHandler(
      events,
      MockStreamHandler.inline(onListen: (_, events) => sink = events),
    );
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    messenger.setMockStreamHandler(events, null);
  });

  test('cria o leitor no primeiro stream e só troca o Media nos '
      'seguintes', () async {
    final session = VlcPlaybackSession(cacheMillis: 5000);
    await session.open('http://iptv.test/1.ts', liveChannelId: 1);
    await session.open('http://iptv.test/2.ts', liveChannelId: 2);

    expect(calls.map((c) => c.method), ['create', 'open', 'open']);
    final options = (calls.first.arguments as Map)['options'] as List;
    expect(options, contains('--network-caching=5000'));
    expect(options, contains('--deinterlace=-1'));
    expect((calls.last.arguments as Map)['url'], 'http://iptv.test/2.ts');

    session.dispose();
    await Future<void>.delayed(Duration.zero);
    expect(calls.map((c) => c.method).skip(3), ['stop', 'dispose']);
  });

  test(
    'os eventos do VLC dão o carregamento, o estado e a proporção',
    () async {
      final session = VlcPlaybackSession(cacheMillis: 5000);
      await session.open('http://iptv.test/1.ts', liveChannelId: 1);
      expect(session.buffering, isTrue);
      expect(session.engineInfo.value, startsWith('VLC · a abrir'));

      sink.success({'event': 'opening'});
      sink.success({'event': 'buffering', 'percent': 40.0});
      await Future<void>.delayed(Duration.zero);
      expect(session.buffering, isTrue);

      sink.success({
        'event': 'video',
        'width': 720,
        'height': 576,
        'sarNum': 64,
        'sarDen': 45,
      });
      sink.success({'event': 'playing'});
      sink.success({'event': 'time', 'ms': 12000});
      // Durante a reprodução o VLC também avisa de buffering.
      sink.success({'event': 'buffering', 'percent': 100.0});
      await Future<void>.delayed(Duration.zero);

      expect(session.buffering, isFalse);
      expect(session.status.value.playing, isTrue);
      expect(session.status.value.position, const Duration(seconds: 12));
      expect(
        session.engineInfo.value,
        'VLC · a tocar · 720×576 · 0:12 · '
        'buffer 100%',
      );

      sink.success({'event': 'error'});
      await Future<void>.delayed(Duration.zero);
      expect(session.error.value, 'O VLC não conseguiu abrir o stream');
      session.dispose();
    },
  );
}
