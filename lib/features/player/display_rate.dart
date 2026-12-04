import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Um modo do ecrã (resolução e frequência).
@immutable
class DisplayMode {
  const DisplayMode({
    required this.id,
    required this.width,
    required this.height,
    required this.hz,
  });

  final int id;
  final int width;
  final int height;
  final double hz;
}

/// O modo com a resolução do atual em que cada imagem do vídeo fica no ecrã
/// o mesmo número de vezes (25 e 50 imagens/s em 50 Hz). null se o atual já
/// serve ou se nenhum serve.
///
/// Entre os que servem, o mais perto da frequência atual: para um vídeo a
/// 25, 50 Hz em vez de 25 Hz (que pisca e torna o menu lento).
DisplayMode? pickDisplayMode(
  List<DisplayMode> modes,
  DisplayMode current,
  double fps,
) {
  if (fps <= 0) return null;
  bool fits(DisplayMode mode) {
    final ratio = mode.hz / fps;
    final repeats = ratio.round();
    // Exato: 24 Hz para um filme a 23,976 repetia uma imagem a cada 40 s.
    return repeats >= 1 && (ratio / repeats - 1).abs() < 0.0005;
  }

  if (fits(current)) return null;
  final candidates =
      modes
          .where(
            (m) =>
                m.width == current.width &&
                m.height == current.height &&
                fits(m),
          )
          .toList()
        ..sort(
          (a, b) =>
              (a.hz - current.hz).abs().compareTo((b.hz - current.hz).abs()),
        );
  return candidates.firstOrNull;
}

/// Põe o ecrã ao ritmo do vídeo que está a tocar (Android).
///
/// Avisa sempre o sistema do ritmo, como o ExoPlayer das outras apps; com
/// `switchMode`, muda também o modo do ecrã, como o "AFR" do Kodi e do
/// TiviMate (a TV pode ficar preta um segundo).
///
/// Não volta ao modo do sistema quando o vídeo pára: ao mudar de canal
/// seriam duas mudanças, cada uma com o ecrã preto. O Android repõe-no
/// sozinho quando se sai da app.
class DisplayRate {
  DisplayRate([this._channel = const MethodChannel('sopro/display')]);

  final MethodChannel _channel;
  double _fps = 0;
  bool _switched = false;

  Future<void> videoFps(double fps, {required bool switchMode}) async {
    if (!Platform.isAndroid) return;
    // O mpv dá 0 ou valores absurdos em streams sem informação.
    if (fps < 10 || fps > 121) return;
    if ((fps - _fps).abs() < 0.01) return;
    _fps = fps;
    try {
      await _channel.invokeMethod<void>('setFrameRate', {'fps': fps});
      if (!switchMode) return;
      final raw = await _channel.invokeMapMethod<String, Object?>('modes');
      if (raw == null) return;
      final modes = [
        for (final m in (raw['modes'] as List<Object?>? ?? const []))
          if (m is Map)
            DisplayMode(
              id: m['id'] as int,
              width: m['width'] as int,
              height: m['height'] as int,
              hz: (m['hz'] as num).toDouble(),
            ),
      ];
      final current = modes.where((m) => m.id == raw['current']).firstOrNull;
      if (current == null) return;
      final mode = pickDisplayMode(modes, current, fps);
      if (mode == null) return;
      await _channel.invokeMethod<void>('setMode', {'id': mode.id});
      _switched = true;
    } on PlatformException {
      // Sem resposta do Android: o vídeo toca na mesma.
    } on MissingPluginException {
      // Versões nativas antigas (ex.: testes).
    }
  }

  /// O utilizador desligou a mudança de modo: volta ao do sistema.
  Future<void> reset() async {
    _fps = 0;
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('setFrameRate', {'fps': 0.0});
      if (_switched) await _channel.invokeMethod<void>('setMode', {'id': 0});
      _switched = false;
    } on PlatformException {
      // Ignorado, como acima.
    } on MissingPluginException {
      // Ignorado, como acima.
    }
  }
}

final displayRate = DisplayRate();
