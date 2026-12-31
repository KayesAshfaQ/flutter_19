import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:calorie_tracker/core/errors/app_exception.dart';
import 'package:calorie_tracker/core/errors/result.dart';
import 'package:calorie_tracker/features/home/data/home_repository.dart';
import 'package:calorie_tracker/features/home/models/home_item.dart';
import 'package:calorie_tracker/features/home/providers/home_provider.dart';

class FakeHomeRepository implements HomeRepository {
  FakeHomeRepository({this.result});

  Result<List<HomeItem>>? result;

  @override
  Future<Result<List<HomeItem>>> fetchItems({CancelToken? cancelToken}) async {
    return result ?? const Success([]);
  }
}

void main() {
  group('HomeProvider', () {
    test('loads items and transitions to loaded on success', () async {
      final repo = FakeHomeRepository(
        result: const Success([
          HomeItem(id: '1', title: 'Welcome', subtitle: 'Starter item'),
        ]),
      );
      final provider = HomeProvider(repository: repo);
      addTearDown(provider.dispose);

      await provider.loadItems();

      expect(provider.status, HomeStatus.loaded);
      expect(provider.items, hasLength(1));
      expect(provider.items.first.title, 'Welcome');
      expect(provider.errorMessage, isNull);
    });

    test('transitions to error when repository returns failure', () async {
      final repo = FakeHomeRepository(
        result: const Failure(NetworkException('Offline')),
      );
      final provider = HomeProvider(repository: repo);
      addTearDown(provider.dispose);

      await provider.loadItems();

      expect(provider.status, HomeStatus.error);
      expect(provider.errorMessage, 'Offline');
    });
  });
}
