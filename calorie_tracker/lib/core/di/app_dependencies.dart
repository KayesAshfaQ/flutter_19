import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'package:calorie_tracker/core/config/app_env.dart';
import 'package:calorie_tracker/core/network/api_client.dart';
import 'package:calorie_tracker/features/home/data/home_repository.dart';

List<SingleChildWidget> buildAppProviders({
  Dio? dio,
  ApiClient? apiClient,
  HomeRepository? homeRepository,
}) {
  return [
    Provider<Dio>(
      create: (_) => dio ?? ApiClient.createDio(baseUrl: AppEnv.apiBaseUrl),
      dispose: (_, client) {
        if (dio == null) {
          client.close();
        }
      },
    ),
    ProxyProvider<Dio, ApiClient>(
      update: (_, dioClient, previous) =>
          apiClient ?? previous ?? ApiClient(dio: dioClient),
    ),
    ProxyProvider<ApiClient, HomeRepository>(
      update: (_, client, previous) =>
          homeRepository ?? previous ?? RemoteHomeRepository(apiClient: client),
    ),
  ];
}
