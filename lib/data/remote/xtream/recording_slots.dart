import '../../../core/utils/time_format.dart';
import '../../local/models/epg_programme.dart';

/// Gravações de um canal sem guia: uma por cada hora certa já completa dos
/// últimos [days] dias, da mais recente para a mais antiga.
List<EpgProgramme> hourlySlots({required DateTime now, required int days}) {
  final thisHour = DateTime(now.year, now.month, now.day, now.hour);
  return [
    for (var i = 1; i < days * 24; i++)
      _slot(thisHour.subtract(Duration(hours: i))),
  ];
}

EpgProgramme _slot(DateTime start) => EpgProgramme()
  ..channelKey = 0
  ..start = start
  ..stop = start.add(const Duration(hours: 1))
  ..title = 'Emissão das ${hhmm(start)}';
