import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_app/features/player/display_rate.dart';

DisplayMode _mode(int id, double hz, {int width = 1920, int height = 1080}) =>
    DisplayMode(id: id, width: width, height: height, hz: hz);

void main() {
  // Uma box típica: 1080p a 60, 59,94, 50, 30, 25, 24 e 23,976 Hz, e 4K.
  final modes = [
    _mode(1, 60),
    _mode(2, 59.94),
    _mode(3, 50),
    _mode(4, 30),
    _mode(5, 25),
    _mode(6, 24),
    _mode(7, 23.976),
    _mode(8, 50, width: 3840, height: 2160),
  ];
  final at60 = modes.first;

  test('canais a 50 e a 25 imagens por segundo passam a 50 Hz', () {
    expect(pickDisplayMode(modes, at60, 50)?.id, 3);
    expect(pickDisplayMode(modes, at60, 25)?.id, 3);
  });

  test('se o modo atual já serve, não muda', () {
    expect(pickDisplayMode(modes, modes[2], 25), isNull);
    expect(pickDisplayMode(modes, at60, 30), isNull);
  });

  test('59,94 e 60 não são o mesmo', () {
    expect(pickDisplayMode(modes, at60, 59.94)?.id, 2);
    expect(pickDisplayMode(modes, modes[1], 60)?.id, 1);
  });

  test('filmes a 23,976 e a 24 vão para a frequência exata', () {
    expect(pickDisplayMode(modes, at60, 23.976)?.id, 7);
    expect(pickDisplayMode(modes, at60, 24)?.id, 6);
  });

  test('nunca muda a resolução', () {
    final only4k = [_mode(1, 60), _mode(8, 50, width: 3840, height: 2160)];
    expect(pickDisplayMode(only4k, only4k.first, 50), isNull);
  });

  test('sem modo que sirva (ou sem ritmo), fica como está', () {
    expect(pickDisplayMode([at60], at60, 50), isNull);
    expect(pickDisplayMode(modes, at60, 0), isNull);
  });
}
