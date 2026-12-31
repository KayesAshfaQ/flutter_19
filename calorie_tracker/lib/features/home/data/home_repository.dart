import 'package:dio/dio.dart';

import 'package:calorie_tracker/core/errors/app_exception.dart';
import 'package:calorie_tracker/core/errors/result.dart';
import 'package:calorie_tracker/core/network/api_client.dart';
import 'package:calorie_tracker/features/home/models/home_item.dart';

abstract interface class HomeRepository {
  Future<Result<List<HomeItem>>> fetchItems({CancelToken? cancelToken});
}

class RemoteHomeRepository implements HomeRepository {
  RemoteHomeRepository({required this._apiClient});

  final ApiClient _apiClient;

  @override
  Future<Result<List<HomeItem>>> fetchItems({CancelToken? cancelToken}) async {
    try {
      final data = await _apiClient.get<List<dynamic>>(
        '/items',
        cancelToken: cancelToken,
      );
      final items = data
          .whereType<Map<String, dynamic>>()
          .map(HomeItem.fromJson)
          .toList(growable: false);
      return Success(items);
    } on AppException catch (e) {
      return Failure(e);
    } catch (e) {
      return Failure(UnknownException('Failed to load home items.', e));
    }
  }
}
