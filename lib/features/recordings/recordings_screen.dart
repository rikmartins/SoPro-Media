import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session_controller.dart';
import '../../app/widgets/section_scaffold.dart';
import '../../data/local/models/media_category.dart';
import '../../data/sources/credentials.dart';
import '../catalog/category_providers.dart';
import '../catalog/widgets/artwork.dart';
import '../catalog/widgets/category_list.dart';
import '../live_tv/live_tv_providers.dart';
import 'channel_recordings_screen.dart';
import 'recordings_providers.dart';

/// O que o fornecedor tem gravado: escolhe-se o canal e depois o programa.
class RecordingsScreen extends StatelessWidget {
  const RecordingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SectionScaffold(
      title: 'Gravações',
      child: CatalogLayout(
        type: CategoryType.live,
        allLabel: 'Todos os canais',
        child: _Channels(),
      ),
    );
  }
}

class _Channels extends ConsumerWidget {
  const _Channels();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoryId = ref.watch(selectedCategoryProvider(CategoryType.live));
    final ids = ref.watch(recordingChannelIdsProvider(categoryId));

    if (ids.isEmpty) {
      final jellyfin = ref.watch(sessionProvider) is JellyfinCredentials;
      return EmptyCatalog(
        icon: Icons.history,
        message: jellyfin
            ? 'Só há gravações em perfis Xtream'
            : categoryId == null
            ? 'O fornecedor não tem canais com gravação'
            : 'Sem canais com gravação neste grupo',
      );
    }

    return ListView.builder(
      key: PageStorageKey('recordings-$categoryId'),
      padding: const EdgeInsets.all(8),
      itemCount: ids.length,
      itemBuilder: (context, index) =>
          _ChannelRow(key: ValueKey(ids[index]), channelId: ids[index]),
    );
  }
}

class _ChannelRow extends ConsumerWidget {
  const _ChannelRow({super.key, required this.channelId});

  final int channelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final channel = ref.watch(liveChannelProvider(channelId));
    if (channel == null) return const SizedBox.shrink();
    final days = channel.catchupDays;

    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      leading: ChannelLogo(url: channel.icon, name: channel.name),
      title: Text(channel.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: days > 0
          ? Text(days == 1 ? 'Último dia' : 'Últimos $days dias')
          : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChannelRecordingsScreen(channel: channel),
        ),
      ),
    );
  }
}
