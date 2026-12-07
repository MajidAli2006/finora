import 'package:finora_accounts/src/data/models/account_dto.dart';
import 'package:finora_accounts/src/data/sources/account_data_source.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';

/// REST-backed source used by the development and production flavours.
final class RemoteAccountDataSource implements AccountDataSource {
  const RemoteAccountDataSource(this._client);

  final ApiClient _client;

  @override
  Future<List<AccountDto>> fetchAll({CancellationToken? cancelToken}) async {
    final rows = await _client.getList('/accounts', cancelToken: cancelToken);
    return rows.map(AccountDto.fromJson).toList(growable: false);
  }

  @override
  Future<AccountDto> fetchById(
    String id, {
    CancellationToken? cancelToken,
  }) async => AccountDto.fromJson(
    await _client.getObject('/accounts/$id', cancelToken: cancelToken),
  );
}
