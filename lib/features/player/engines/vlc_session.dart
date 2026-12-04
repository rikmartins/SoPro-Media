import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/time_format.dart';
import '../../../data/remote/xtream/xtream_api.dart';
import '../widgets/vod_controls.dart';
import 'native_session.dart';

/// VLC (libVLC), com desentrelaçamento: o leitor que lida com quase tudo.
///
/// Ligado à mão (`VlcBridge.kt`, canal `sopro/vlc`): o libVLC desenha numa
/// textura do Flutter, como o ExoPlayer. O plugin `flutter_vlc_player`
/// desenhava numa vista nativa que com o Flutter atual nem arrancava.
///
/// Um leitor por sessão, criado no primeiro stream; trocar de canal só
/// troca o `Media`.
class VlcPlaybackSession extends NativeEngineSession {
  /// [cacheMillis]: quanto o VLC junta antes de começar (o perfil de
  /// buffer).
  VlcPlaybackSession({required this.cacheMillis});

  static const _channel = MethodChannel('sopro/vlc');

  final int cacheMillis;

  final _texture = ValueNotifier<int?>(null);
  final _aspectRatio = ValueNotifier<double?>(null);
  Future<int?>? _creating;
  StreamSubscription<dynamic>? _events;

  String _state = 'a criar';
  Duration _position = Duration.zero;
  Duration _length = Duration.zero;
  bool _playing = false;
  bool _ended = false;
  double _buffer = 0;
  String? _size;

  /// O VOD pede uma posição: aplica-se quando o vídeo começa a tocar.
  Duration? _start;

  /// Há um stream pedido (para os "stopped" de trocar de canal não
  /// esconderem o carregamento).
  bool _wanted = false;

  @override
  bool get sharesView => true;

  List<String> get options => [
    '--network-caching=$cacheMillis',
    '--live-caching=$cacheMillis',
    '--http-reconnect',
    '--http-user-agent=${XtreamApi.defaultUserAgent}',
    // O desporto em 1080i (Sport TV Full HD) só fica fluido desentrelaçado
    // a 50 imagens por segundo. -1 = só quando o vídeo é entrelaçado.
    '--deinterlace=-1',
    '--deinterlace-mode=yadif2x',
  ];

  Future<int?> _player() => _creating ??= _create();

  Future<int?> _create() async {
    _report('a criar');
    final id = await _channel.invokeMethod<int>('create', {'options': options});
    if (id == null) return null;
    if (disposed) {
      _channel.invokeMethod<void>('dispose', {'id': id}).ignore();
      return null;
    }
    _events = EventChannel('sopro/vlc/events/$id')
        .receiveBroadcastStream()
        .listen(_onEvent);
    _texture.value = id;
    return id;
  }

  @override
  Future<void> load(String url, {Duration? start}) async {
    _start = start;
    _wanted = true;
    _position = Duration.zero;
    _length = Duration.zero;
    _playing = false;
    _ended = false;
    final id = await _player();
    if (id == null || disposed || !_wanted) return;
    _report('a abrir');
    await _channel.invokeMethod<void>('open', {'id': id, 'url': url});
  }

  @override
  Future<void> unload() async {
    _wanted = false;
    _start = null;
    final id = _texture.value;
    if (id != null) await _channel.invokeMethod<void>('stop', {'id': id});
  }

  @override
  Future<void> seek(Duration position) async {
    final id = _texture.value;
    if (id == null) return;
    await _channel.invokeMethod<void>('seek', {
      'id': id,
      'ms': position.inMilliseconds,
    });
  }

  @override
  Future<void> togglePause() async {
    final id = _texture.value;
    if (id == null) return;
    await _channel.invokeMethod<void>(_playing ? 'pause' : 'play', {'id': id});
  }

  void _onEvent(dynamic data) {
    if (disposed || data is! Map) return;
    switch (data['event']) {
      case 'opening':
        _report('a abrir o stream');
        setBuffering(true);
      case 'buffering':
        _buffer = (data['percent'] as num?)?.toDouble() ?? 0;
        // Durante a reprodução o VLC também avisa (a 100%).
        if (!_playing) setBuffering(_buffer < 100);
        _report(_state);
      case 'playing':
        _playing = true;
        _ended = false;
        setBuffering(false);
        _report('a tocar');
        final start = _start;
        _start = null;
        if (start != null && start > Duration.zero) seek(start).ignore();
      case 'paused':
        _playing = false;
        _report('em pausa');
      case 'stopped':
        _playing = false;
        // Ao trocar de canal o VLC pára o anterior antes de abrir o novo.
        if (!_wanted) setBuffering(false);
        _report('parado');
      case 'ended':
        _playing = false;
        _ended = true;
        _report('terminou');
      case 'error':
        _playing = false;
        setError('O VLC não conseguiu abrir o stream');
        _report('erro');
      case 'time':
        _position = Duration(milliseconds: (data['ms'] as num?)?.toInt() ?? 0);
        _report(_state);
      case 'length':
        final ms = (data['ms'] as num?)?.toInt() ?? 0;
        _length = Duration(milliseconds: ms < 0 ? 0 : ms);
        _report(_state);
      case 'video':
        final width = (data['width'] as num?)?.toDouble() ?? 0;
        final height = (data['height'] as num?)?.toDouble() ?? 0;
        final sarNum = (data['sarNum'] as num?)?.toDouble() ?? 1;
        final sarDen = (data['sarDen'] as num?)?.toDouble() ?? 1;
        if (width > 0 && height > 0) {
          final sar = sarNum > 0 && sarDen > 0 ? sarNum / sarDen : 1.0;
          _aspectRatio.value = width * sar / height;
          _size = '${width.round()}×${height.round()}';
          _report(_state);
        }
    }
  }

  void _report(String state) {
    _state = state;
    setStatus(
      VodStatus(
        position: _position,
        duration: _length,
        playing: _playing,
        completed: _ended,
      ),
    );
    setInfo(
      [
        'VLC',
        state,
        ?_size,
        formatPosition(_position),
        'buffer ${_buffer.round()}%',
      ].join(' · '),
    );
  }

  @override
  Widget view() => ValueListenableBuilder<int?>(
    valueListenable: _texture,
    builder: (context, id, _) {
      if (id == null) return const SizedBox.expand();
      return ValueListenableBuilder<double?>(
        valueListenable: _aspectRatio,
        builder: (context, aspectRatio, _) => Center(
          child: AspectRatio(
            aspectRatio: aspectRatio ?? 16 / 9,
            child: Texture(textureId: id),
          ),
        ),
      );
    },
  );

  @override
  void dispose() {
    final id = _texture.value;
    super.dispose();
    _events?.cancel();
    if (id != null) {
      _channel.invokeMethod<void>('dispose', {'id': id}).ignore();
    }
    _texture.dispose();
    _aspectRatio.dispose();
  }
}
