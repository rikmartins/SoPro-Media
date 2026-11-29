import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

import '../../app/providers.dart';
import '../../app/session_controller.dart';
import '../../data/local/models/epg_programme.dart';
import '../../data/local/models/live_channel.dart';
import '../../data/local/models/media_category.dart';
import '../../data/local/models/sync_state.dart';
import '../catalog/category_providers.dart';
import '../live_tv/favorites.dart';

/// Os canais do grupo que o fornecedor grava, pela ordem dele (`null` =
/// todos, menos os dos grupos ocultos).
final recordingChannelIdsProvider = Provider.autoDispose
    .family<List<int>, int?>((ref, categoryId) {
      ref.watch(catalogVersionProvider(SyncKind.live));
      final channels = ref.watch(isarProvider).liveChannels;
      if (categoryId == kFavoritesGroup) {
        final favorites = ref.watch(favoriteChannelsProvider);
        final found =
            channels
                .getAllSync(favorites.toList())
                .nonNulls
                .where((channel) => channel.hasCatchup)
                .toList()
              ..sort((a, b) => a.sortIndex.compareTo(b.sortIndex));
        return [for (final channel in found) channel.id];
      }
      if (categoryId != null) {
        return channels
            .where()
            .categoryIdEqualToAnySortIndex(categoryId)
            .filter()
            .hasCatchupEqualTo(true)
            .idProperty()
            .findAllSync();
      }

      final hidden = ref.watch(hiddenCategoriesProvider(CategoryType.live));
      final recorded = channels.where().filter().hasCatchupEqualTo(true);
      if (hidden.isEmpty) {
        return recorded.sortBySortIndex().idProperty().findAllSync();
      }
      return recorded
          .not()
          .anyOf(hidden, (q, id) => q.categoryIdEqualTo(id))
          .sortBySortIndex()
          .idProperty()
          .findAllSync();
    });

/// As gravações de um canal, pedidas ao servidor de cada vez que se abre:
/// há sempre programas novos. Sem repetições automáticas, para não insistir
/// num painel que já recusou.
final channelRecordingsProvider = FutureProvider.autoDispose
    .family<List<EpgProgramme>, int>((ref, channelId) async {
      final client = ref.watch(sourceClientProvider);
      if (client == null) return const [];
      return client.recordings(channelId);
    }, retry: (_, _) => null);
