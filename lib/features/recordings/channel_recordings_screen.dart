import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/time_format.dart';
import '../../data/local/models/epg_programme.dart';
import '../../data/local/models/live_channel.dart';
import '../../data/sources/source_exception.dart';
import '../player/play_recording.dart';
import 'recordings_providers.dart';

/// As gravações de um canal, um dia de cada vez.
class ChannelRecordingsScreen extends ConsumerStatefulWidget {
  const ChannelRecordingsScreen({super.key, required this.channel});

  final LiveChannel channel;

  @override
  ConsumerState<ChannelRecordingsScreen> createState() =>
      _ChannelRecordingsScreenState();
}

class _ChannelRecordingsScreenState
    extends ConsumerState<ChannelRecordingsScreen> {
  DateTime? _day;

  @override
  Widget build(BuildContext context) {
    final id = widget.channel.id;
    final recordings = ref.watch(channelRecordingsProvider(id));

    return Scaffold(
      appBar: AppBar(title: Text(widget.channel.name)),
      body: SafeArea(
        top: false,
        child: switch (recordings) {
          AsyncData(:final value) when value.isEmpty => const Center(
            child: Text('Sem gravações neste canal'),
          ),
          AsyncData(:final value) => _byDay(value),
          AsyncError(:final error) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  error is SourceException
                      ? error.message
                      : 'Não foi possível carregar as gravações',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  autofocus: true,
                  onPressed: () =>
                      ref.invalidate(channelRecordingsProvider(id)),
                  child: const Text('Tentar de novo'),
                ),
              ],
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Widget _byDay(List<EpgProgramme> recordings) {
    // Já vêm do mais recente para o mais antigo.
    final days = {for (final p in recordings) _dayOf(p.start)}.toList();
    final day = days.contains(_day) ? _day! : days.first;
    final programmes = [
      for (final p in recordings)
        if (_dayOf(p.start) == day) p,
    ];
    final now = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            itemCount: days.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) => ChoiceChip(
              label: Text(_dayLabel(days[index], now)),
              selected: days[index] == day,
              showCheckmark: false,
              onSelected: (_) => setState(() => _day = days[index]),
            ),
          ),
        ),
        const Divider(),
        Expanded(
          child: ListView.builder(
            // Cada dia começa no topo.
            key: ValueKey(day),
            padding: const EdgeInsets.all(8),
            itemCount: programmes.length,
            itemBuilder: (context, index) {
              final programme = programmes[index];
              final minutes = programme.stop
                  .difference(programme.start)
                  .inMinutes;
              return ListTile(
                // O comando começa na gravação mais recente.
                autofocus: index == 0 && _day == null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                leading: Text(
                  hhmm(programme.start),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                title: Text(
                  programme.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  ['$minutes min', ?programme.description].join('  ·  '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.play_arrow_rounded),
                onTap: () =>
                    playRecording(context, ref, widget.channel, programme),
              );
            },
          ),
        ),
      ],
    );
  }
}

DateTime _dayOf(DateTime time) {
  final local = time.toLocal();
  return DateTime(local.year, local.month, local.day);
}

const _weekdays = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

String _dayLabel(DateTime day, DateTime now) {
  if (day == DateTime(now.year, now.month, now.day)) return 'Hoje';
  if (day == DateTime(now.year, now.month, now.day - 1)) return 'Ontem';
  return '${_weekdays[day.weekday - 1]} ${day.day}/${day.month}';
}
