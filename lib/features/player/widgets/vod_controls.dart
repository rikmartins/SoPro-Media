import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/time_format.dart';

/// Onde vai um filme e se está a tocar.
@immutable
class VodStatus {
  const VodStatus({
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.playing = false,
    this.completed = false,
  });

  final Duration position;

  /// Zero = desconhecida (direto).
  final Duration duration;
  final bool playing;
  final bool completed;
}

/// O que os controlos precisam de um leitor.
abstract interface class VodPlayback {
  ValueListenable<VodStatus> get status;

  Future<void> seek(Duration position);

  Future<void> togglePause();
}

/// Controlos dos filmes nos leitores do Android (ExoPlayer e VLC); no mpv
/// são os do media_kit.
///
/// Pensados para o comando: OK mostra-os, esquerda/direita andam 10 s
/// mesmo com eles escondidos, e escondem-se sozinhos enquanto o filme toca.
class VodControlsOverlay extends StatefulWidget {
  const VodControlsOverlay({
    super.key,
    required this.playback,
    required this.child,
  });

  static const step = Duration(seconds: 10);

  final VodPlayback playback;
  final Widget child;

  @override
  State<VodControlsOverlay> createState() => _VodControlsOverlayState();
}

class _VodControlsOverlayState extends State<VodControlsOverlay> {
  static const _hideAfter = Duration(seconds: 5);

  final _root = FocusNode(debugLabel: 'vod');
  final _playButton = FocusNode(debugLabel: 'vod-play');
  bool _visible = true;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    widget.playback.status.addListener(_onStatus);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _playButton.requestFocus();
    });
    _scheduleHide();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    widget.playback.status.removeListener(_onStatus);
    _root.dispose();
    _playButton.dispose();
    super.dispose();
  }

  /// Em pausa ficam à vista.
  void _onStatus() {
    if (!widget.playback.status.value.playing && !_visible) _show();
  }

  void _show() {
    if (!_visible) {
      setState(() => _visible = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _playButton.requestFocus();
      });
    }
    _scheduleHide();
  }

  void _hide() {
    if (!_visible) return;
    setState(() => _visible = false);
    // O foco fica aqui, para as teclas continuarem a chegar.
    _root.requestFocus();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(_hideAfter, () {
      if (mounted && widget.playback.status.value.playing) _hide();
    });
  }

  void _jump(Duration delta) {
    final status = widget.playback.status.value;
    var target = status.position + delta;
    if (target < Duration.zero) target = Duration.zero;
    if (status.duration > Duration.zero && target > status.duration) {
      target = status.duration;
    }
    widget.playback.seek(target);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (_visible) {
      _scheduleHide();
      return KeyEventResult.ignored;
    }
    if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      _jump(
        key == LogicalKeyboardKey.arrowLeft
            ? -VodControlsOverlay.step
            : VodControlsOverlay.step,
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.mediaPlayPause) {
      widget.playback.togglePause();
      return KeyEventResult.handled;
    }
    if (key != LogicalKeyboardKey.select &&
        key != LogicalKeyboardKey.enter &&
        key != LogicalKeyboardKey.arrowUp &&
        key != LogicalKeyboardKey.arrowDown) {
      // Voltar e o resto seguem para o ecrã.
      return KeyEventResult.ignored;
    }
    _show();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _root,
      autofocus: true,
      onKeyEvent: _onKey,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _visible ? _hide() : _show(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            widget.child,
            if (_visible)
              Align(
                alignment: Alignment.bottomCenter,
                child: _Bar(
                  playback: widget.playback,
                  playButton: _playButton,
                  onJump: (delta) {
                    _jump(delta);
                    _scheduleHide();
                  },
                  onToggle: () {
                    widget.playback.togglePause();
                    _scheduleHide();
                  },
                  onSeek: (position) {
                    widget.playback.seek(position);
                    _scheduleHide();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.playback,
    required this.playButton,
    required this.onJump,
    required this.onToggle,
    required this.onSeek,
  });

  final VodPlayback playback;
  final FocusNode playButton;
  final ValueChanged<Duration> onJump;
  final VoidCallback onToggle;
  final ValueChanged<Duration> onSeek;

  @override
  Widget build(BuildContext context) {
    const white = Colors.white;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black87],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 12),
          child: ValueListenableBuilder<VodStatus>(
            valueListenable: playback.status,
            builder: (context, status, _) {
              final total = status.duration;
              final progress = total > Duration.zero
                  ? (status.position.inMilliseconds / total.inMilliseconds)
                        .clamp(0.0, 1.0)
                  : null;
              const style = TextStyle(
                color: white,
                fontFeatures: [FontFeature.tabularFigures()],
              );
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (progress != null)
                    Row(
                      children: [
                        Text(formatPosition(status.position), style: style),
                        const SizedBox(width: 12),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) => GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTapDown: (details) => onSeek(
                                total *
                                    (details.localPosition.dx /
                                            constraints.maxWidth)
                                        .clamp(0.0, 1.0),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 4,
                                  borderRadius: BorderRadius.circular(2),
                                  backgroundColor: Colors.white24,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(formatPosition(total), style: style),
                      ],
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        tooltip: 'Recuar 10 s',
                        color: white,
                        iconSize: 32,
                        icon: const Icon(Icons.replay_10),
                        onPressed: () => onJump(-VodControlsOverlay.step),
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        focusNode: playButton,
                        tooltip: status.playing ? 'Pausa' : 'Continuar',
                        color: white,
                        iconSize: 44,
                        icon: Icon(
                          status.playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                        onPressed: onToggle,
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        tooltip: 'Avançar 10 s',
                        color: white,
                        iconSize: 32,
                        icon: const Icon(Icons.forward_10),
                        onPressed: () => onJump(VodControlsOverlay.step),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
