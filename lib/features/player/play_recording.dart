import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session_controller.dart';
import '../../data/local/models/epg_programme.dart';
import '../../data/local/models/live_channel.dart';
import '../../data/sources/source_exception.dart';
import 'player_screen.dart';

/// Abre a gravação de um programa em ecrã inteiro (Guia e Gravações).
Future<void> playRecording(
  BuildContext context,
  WidgetRef ref,
  LiveChannel channel,
  EpgProgramme programme,
) async {
  final client = ref.read(sourceClientProvider);
  if (client == null) return;
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  try {
    final request = await client.catchup(channel.id, programme);
    if (request == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gravação não disponível')),
      );
      return;
    }
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => PlayerScreen.vod(
            title: '${channel.name} · ${programme.title}',
            request: request,
          ),
        ),
      ),
    );
  } on SourceException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  }
}
