import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_vlc_player/flutter_vlc_player.dart';

import '../../../data/remote/xtream/xtream_api.dart';
import '../../../core/utils/time_format.dart';
import '../widgets/vod_controls.dart';
import 'native_session.dart';

/// VLC (libVLC), com desentrelaçamento: o leitor que lida com quase tudo.
///
/// O controlador do `flutter_vlc_player` pertence à vista nativa onde é
/// desenhado e não sobrevive a ela (uma vista nova volta a inicializá-lo, o
/// que falha). Por isso é a vista ([_VlcView]) que o cria e o fecha; a
/// sessão guarda o stream pedido e passa-lho quando a vista aparece.
class VlcPlaybackSession extends NativeEngineSession {
  /// [cacheMillis]: quanto o VLC junta antes de começar (o perfil de
  /// buffer).
  VlcPlaybackSession({required this.cacheMillis});

  final int cacheMillis;

  _VlcViewState? _view;
  String? _url;
  Duration? _start;

  late final options = VlcPlayerOptions(
    advanced: VlcAdvancedOptions([
      VlcAdvancedOptions.networkCaching(cacheMillis),
      VlcAdvancedOptions.liveCaching(cacheMillis),
    ]),
    http: VlcHttpOptions([
      VlcHttpOptions.httpReconnect(true),
      VlcHttpOptions.httpUserAgent(XtreamApi.defaultUserAgent),
    ]),
    // O desporto em 1080i (Sport TV Full HD) só fica fluido desentrelaçado
    // a 50 imagens por segundo. -1 = só quando o vídeo é entrelaçado.
    extras: const ['--deinterlace=-1', '--deinterlace-mode=yadif2x'],
  );

  @override
  Future<void> load(String url, {Duration? start}) async {
    _url = url;
    _start = start;
    await _view?._play(url);
  }

  @override
  Future<void> unload() async {
    _url = null;
    _start = null;
    await _view?._stop();
  }

  /// O VOD pede uma posição: aplica-se quando o vídeo começa a tocar.
  Duration? _takeStart() {
    final start = _start;
    _start = null;
    return start;
  }

  @override
  Future<void> seek(Duration position) async =>
      _view?._controller?.seekTo(position);

  @override
  Future<void> togglePause() async {
    final controller = _view?._controller;
    if (controller == null || !controller.value.isInitialized) return;
    controller.value.isPlaying
        ? await controller.pause()
        : await controller.play();
  }

  void _onValue(VlcPlayerController controller) {
    final value = controller.value;
    setInfo(
      [
        'VLC',
        value.playingState.name,
        value.isInitialized ? 'iniciado' : 'a iniciar',
        if (value.size.width > 0)
          '${value.size.width.round()}×${value.size.height.round()}',
        formatPosition(value.position),
        'buffer ${value.bufferPercent.round()}%',
      ].join(' · '),
    );
    if (value.hasError) {
      setError(
        'O VLC não conseguiu abrir o stream (${value.errorDescription})',
      );
      return;
    }
    final state = value.playingState;
    // Ao trocar de canal o VLC pára o anterior antes de abrir o novo.
    final opening =
        !value.isPlaying &&
        (state == PlayingState.initializing ||
            state == PlayingState.initialized ||
            state == PlayingState.buffering ||
            (state == PlayingState.stopped && _url != null));
    final refilling = value.isBuffering && value.bufferPercent < 100;
    setBuffering(opening || refilling);
    if (value.isPlaying) {
      final start = _takeStart();
      if (start != null && start > Duration.zero) {
        controller.seekTo(start).ignore();
      }
    }
    setStatus(
      VodStatus(
        position: value.position,
        duration: value.duration,
        playing: value.isPlaying,
        completed: value.isEnded,
      ),
    );
  }

  @override
  Widget view() => _VlcView(session: this);
}

class _VlcView extends StatefulWidget {
  const _VlcView({required this.session});

  final VlcPlaybackSession session;

  @override
  State<_VlcView> createState() => _VlcViewState();
}

class _VlcViewState extends State<_VlcView> {
  VlcPlayerController? _controller;

  /// O stream que o controlador deve ter (pode mudar antes de ele estar
  /// pronto).
  String? _wanted;

  VlcPlaybackSession get _session => widget.session;

  @override
  void initState() {
    super.initState();
    // Uma vista de cada vez: a anterior larga o stream (depois deste
    // frame, que ela não pode mudar a meio da construção desta).
    final previous = _session._view;
    if (previous != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => previous._stop());
    }
    _session._view = this;
    final url = _session._url;
    if (url != null) _create(url);
  }

  @override
  void dispose() {
    if (_session._view == this) _session._view = null;
    _controller?.dispose().ignore();
    super.dispose();
  }

  void _create(String url) {
    final controller = VlcPlayerController.network(
      url,
      hwAcc: HwAcc.auto,
      autoPlay: true,
      options: _session.options,
    );
    _wanted = url;
    controller.addListener(() => _onValue(controller));
    controller.addOnInitListener(() {
      // Pediram outro canal enquanto este se preparava.
      final wanted = _wanted;
      if (wanted != null && wanted != url && controller == _controller) {
        controller.setMediaFromNetwork(wanted, hwAcc: HwAcc.auto).ignore();
      }
    });
    _controller = controller;
  }

  Future<void> _play(String url) async {
    final controller = _controller;
    if (controller == null) {
      if (mounted) setState(() => _create(url));
      return;
    }
    _wanted = url;
    if (controller.value.isInitialized) {
      await controller.setMediaFromNetwork(url, hwAcc: HwAcc.auto);
    }
  }

  /// Fecha o leitor (e a ligação): o próximo stream cria outro.
  Future<void> _stop() async {
    final controller = _controller;
    if (controller == null) return;
    _wanted = null;
    if (mounted) setState(() => _controller = null);
    await controller.dispose();
  }

  void _onValue(VlcPlayerController controller) {
    if (controller == _controller) _session._onValue(controller);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return const SizedBox.expand();
    return ValueListenableBuilder<VlcPlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) => Center(
        child: VlcPlayer(
          // Sempre a mesma vista nativa para este controlador.
          key: ObjectKey(controller),
          controller: controller,
          aspectRatio: value.size.width > 0 && value.size.height > 0
              ? value.aspectRatio
              : 16 / 9,
        ),
      ),
    );
  }
}
