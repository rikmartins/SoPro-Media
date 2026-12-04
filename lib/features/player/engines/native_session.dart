import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../data/remote/xtream/xtream_api.dart';
import '../../../data/sources/source_client.dart';
import '../../../data/sources/source_exception.dart';
import '../playback_session.dart';
import '../widgets/vod_controls.dart';

/// O que o ExoPlayer e o VLC têm em comum: estado para a UI, progresso
/// para o Jellyfin e os controlos dos filmes.
///
/// Os dois desenham numa vista nativa do Android, que só pode estar num
/// sítio de cada vez (ver [sharesView]).
abstract class NativeEngineSession implements PlaybackSession, VodPlayback {
  /// Os painéis que filtram o User-Agent na API costumam filtrá-lo também
  /// nos streams.
  static const headers = {'User-Agent': XtreamApi.defaultUserAgent};

  final _liveChannel = ValueNotifier<int?>(null);
  final _error = ValueNotifier<String?>(null);
  final _bufferingEvents = StreamController<bool>.broadcast();
  final _status = ValueNotifier(const VodStatus());
  final _info = ValueNotifier<String?>(null);
  bool _buffering = false;
  bool _disposed = false;

  @override
  ValueListenable<int?> get liveChannel => _liveChannel;

  @override
  ValueListenable<String?> get error => _error;

  @override
  bool get buffering => _buffering;

  @override
  Stream<bool> get bufferingStream => _bufferingEvents.stream;

  @override
  ValueListenable<VodStatus> get status => _status;

  @override
  bool get sharesView => false;

  @override
  ValueListenable<String?> get engineInfo => _info;

  bool get disposed => _disposed;

  /// Abre [url] no leitor (o anterior já foi parado).
  @protected
  Future<void> load(String url, {Duration? start});

  /// Pára o stream e fecha a ligação ao servidor.
  @protected
  Future<void> unload();

  /// O vídeo, sem controlos.
  @protected
  Widget view();

  @protected
  void setBuffering(bool value) {
    if (value == _buffering || _disposed) return;
    _buffering = value;
    _bufferingEvents.add(value);
  }

  /// O leitor queixou-se. O URL vem às vezes na mensagem: sem a
  /// palavra-passe nem o token.
  @protected
  void setError(String message) {
    if (_disposed) return;
    _error.value = scrubSecrets(message);
    setBuffering(false);
  }

  @protected
  void setInfo(String info) {
    if (!_disposed) _info.value = info;
  }

  @protected
  void setStatus(VodStatus status) {
    if (!_disposed) _status.value = status;
  }

  @override
  Future<void> open(
    String url, {
    int? liveChannelId,
    Duration? start,
    PlaybackReporter? reporter,
  }) async {
    _endReport();
    _error.value = null;
    _liveChannel.value = liveChannelId;
    _status.value = const VodStatus();
    _info.value = null;
    setBuffering(true);
    _startReport(reporter, start ?? Duration.zero);
    try {
      await load(url, start: start);
    } on PlatformException catch (e) {
      setError(e.message ?? e.code);
    } catch (e) {
      setError('$e');
    }
  }

  @override
  Future<void> fail(String message, {int? liveChannelId}) async {
    _endReport();
    _liveChannel.value = liveChannelId;
    _error.value = message;
    setBuffering(false);
    await unload();
  }

  @override
  Future<void> stop() async {
    _endReport();
    _liveChannel.value = null;
    _error.value = null;
    setBuffering(false);
    await unload();
  }

  @override
  Widget video({bool controls = false}) =>
      controls ? VodControlsOverlay(playback: this, child: view()) : view();

  @override
  void dispose() {
    _endReport();
    _disposed = true;
    unload().ignore();
    _liveChannel.dispose();
    _error.dispose();
    _status.dispose();
    _info.dispose();
    _bufferingEvents.close();
  }

  // --- Progresso para o servidor (Jellyfin) --------------------------------

  static const _reportInterval = Duration(seconds: 10);

  PlaybackReporter? _reporter;
  Timer? _reportTimer;

  void _startReport(PlaybackReporter? reporter, Duration start) {
    if (reporter == null) return;
    _reporter = reporter;
    reporter.started(start);
    _reportTimer = Timer.periodic(_reportInterval, (_) {
      final status = _status.value;
      reporter.progress(
        status.position,
        paused: !status.playing,
        duration: status.duration,
      );
    });
  }

  void _endReport() {
    _reportTimer?.cancel();
    _reportTimer = null;
    final reporter = _reporter;
    _reporter = null;
    final status = _status.value;
    // Visto até ao fim: o servidor marca-o como visto.
    reporter?.stopped(
      status.completed && status.duration > Duration.zero
          ? status.duration
          : status.position,
      duration: status.duration,
    );
  }
}
