import '../../data/local/models/app_settings.dart';

extension PlayerEngineText on PlayerEngine {
  String get label => switch (this) {
    PlayerEngine.mpv => 'mpv',
    PlayerEngine.exoplayer => 'ExoPlayer',
    PlayerEngine.vlc => 'VLC',
  };

  String get description => switch (this) {
    PlayerEngine.mpv =>
      'O leitor da app. Muda a frequência do ecrã para a do vídeo, mas não '
          'desentrelaça (canais 1080i, como a Sport TV Full HD).',
    PlayerEngine.exoplayer =>
      'O leitor do Android, o da maioria das apps de IPTV. O vídeo vai da '
          'placa para o ecrã pelo caminho do sistema, que desentrelaça.',
    PlayerEngine.vlc =>
      'Abre quase tudo e desentrelaça. A pré-visualização fecha ao abrir o '
          'ecrã inteiro (o canal volta a abrir).',
  };
}
