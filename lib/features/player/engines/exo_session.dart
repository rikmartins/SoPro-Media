import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../core/utils/time_format.dart';
import '../widgets/vod_controls.dart';
import 'native_session.dart';

/// ExoPlayer, o leitor do próprio Android (o da maioria das apps de IPTV).
///
/// Descodifica no MediaCodec (que nas boxes Amlogic também desentrelaça) e
/// entrega as imagens numa textura do Flutter. A vista nativa
/// (`VideoViewType.platformView`) não serve: o próprio plugin desaconselha-a
/// no Android, e nos telemóveis o vídeo não aparecia. Como textura, o mesmo
/// vídeo pode estar na pré-visualização e no ecrã inteiro.
///
/// Um controlador por stream: o `video_player` não troca de URL.
class ExoPlaybackSession extends NativeEngineSession {
  final _controller = ValueNotifier<VideoPlayerController?>(null);

  /// Sobe a cada stream: o que estava a abrir quando outro foi pedido já
  /// não conta.
  int _generation = 0;

  @override
  bool get sharesView => true;

  @override
  Future<void> load(String url, {Duration? start}) async {
    final generation = ++_generation;
    // Antes de abrir o novo: a conta pode só aceitar uma ligação.
    await _release();
    if (generation != _generation || disposed) return;

    final controller = VideoPlayerController.networkUrl(
      Uri.parse(url),
      httpHeaders: NativeEngineSession.headers,
    );
    controller.addListener(() => _onValue(controller));
    _controller.value = controller;
    await controller.initialize();
    if (generation != _generation || disposed) return;
    if (start != null && start > Duration.zero) {
      await controller.seekTo(start);
    }
    await controller.play();
  }

  void _onValue(VideoPlayerController controller) {
    if (controller != _controller.value) return;
    final value = controller.value;
    setInfo(
      [
        'ExoPlayer',
        value.isInitialized ? 'iniciado' : 'a iniciar',
        if (value.isBuffering) 'a carregar',
        if (value.isPlaying) 'a tocar',
        if (value.size.width > 0)
          '${value.size.width.round()}×${value.size.height.round()}',
        formatPosition(value.position),
      ].join(' · '),
    );
    if (value.hasError) {
      setError(value.errorDescription ?? 'Erro do ExoPlayer');
      return;
    }
    setBuffering(!value.isInitialized || value.isBuffering);
    setStatus(
      VodStatus(
        position: value.position,
        // Nos diretos o ExoPlayer não sabe a duração (vem negativa).
        duration: value.duration.isNegative ? Duration.zero : value.duration,
        playing: value.isPlaying,
        completed: value.isCompleted,
      ),
    );
  }

  Future<void> _release() async {
    final old = _controller.value;
    if (old == null) return;
    if (!disposed) _controller.value = null;
    await old.dispose();
  }

  @override
  Future<void> unload() async {
    _generation++;
    await _release();
  }

  @override
  Future<void> seek(Duration position) async =>
      _controller.value?.seekTo(position);

  @override
  Future<void> togglePause() async {
    final controller = _controller.value;
    if (controller == null) return;
    controller.value.isPlaying
        ? await controller.pause()
        : await controller.play();
  }

  @override
  Widget view() => ValueListenableBuilder<VideoPlayerController?>(
    valueListenable: _controller,
    builder: (context, controller, _) {
      if (controller == null) return const SizedBox.expand();
      return ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          if (!value.isInitialized) return const SizedBox.expand();
          return Center(
            child: AspectRatio(
              aspectRatio: value.aspectRatio,
              child: VideoPlayer(controller),
            ),
          );
        },
      );
    },
  );

  @override
  void dispose() {
    super.dispose();
    _controller.dispose();
  }
}
