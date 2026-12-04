import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_app/features/player/widgets/vod_controls.dart';

class _FakePlayback implements VodPlayback {
  final _status = ValueNotifier(
    const VodStatus(
      position: Duration(minutes: 1),
      duration: Duration(minutes: 90),
      playing: true,
    ),
  );
  final seeks = <Duration>[];
  var toggles = 0;

  @override
  ValueListenable<VodStatus> get status => _status;

  @override
  Future<void> seek(Duration position) async => seeks.add(position);

  @override
  Future<void> togglePause() async {
    toggles++;
    final status = _status.value;
    _status.value = VodStatus(
      position: status.position,
      duration: status.duration,
      playing: !status.playing,
    );
  }
}

Future<_FakePlayback> _pump(WidgetTester tester) async {
  final playback = _FakePlayback();
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: VodControlsOverlay(
          playback: playback,
          child: const ColoredBox(color: Colors.black),
        ),
      ),
    ),
  );
  await tester.pump();
  return playback;
}

void main() {
  testWidgets('mostra o progresso e pausa no botão', (tester) async {
    final playback = await _pump(tester);
    expect(find.text('1:00'), findsOneWidget);
    expect(find.text('1:30:00'), findsOneWidget);
    expect(find.byTooltip('Pausa'), findsOneWidget);

    await tester.tap(find.byTooltip('Pausa'));
    await tester.pump();
    expect(playback.toggles, 1);
    expect(find.byTooltip('Continuar'), findsOneWidget);

    // Em pausa não se escondem.
    await tester.pump(const Duration(seconds: 6));
    expect(find.byTooltip('Continuar'), findsOneWidget);
  });

  testWidgets('escondem-se a tocar; com o comando, esquerda/direita andam '
      '10 s e OK mostra-os', (tester) async {
    final playback = await _pump(tester);
    await tester.pump(const Duration(seconds: 6));
    expect(find.byTooltip('Pausa'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    expect(playback.seeks, [
      const Duration(minutes: 1, seconds: 10),
      const Duration(seconds: 50),
    ]);
    expect(find.byTooltip('Pausa'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump();
    expect(find.byTooltip('Pausa'), findsOneWidget);

    // Com eles à vista, OK carrega no botão com o foco (pausa).
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump();
    expect(playback.toggles, 1);
  });
}
