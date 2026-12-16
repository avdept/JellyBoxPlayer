import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/services/server_data_cleaner.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/account/server_account.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';

export 'package:jplayer/src/data/storages/download_database.dart'
    show DownloadSummary;

typedef AccountRemoval = ({bool shared, DownloadSummary downloads});

class AccountActions {
  const AccountActions(this._ref);

  final Ref _ref;

  Future<AccountRemoval> removalPreview(ServerAccount account) async {
    final shared = _ref
        .read(accountsProvider)
        .any(
          (other) =>
              other.serverId == account.serverId &&
              other.userId != account.userId,
        );
    final downloads = await ServerDataCleaner(
      account.serverId,
      userId: account.userId,
    ).downloads(wholeServer: !shared);
    return (shared: shared, downloads: downloads);
  }
}

final accountActionsProvider = Provider<AccountActions>(AccountActions.new);
