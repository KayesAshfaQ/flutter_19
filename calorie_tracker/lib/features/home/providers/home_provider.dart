import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:calorie_tracker/core/errors/result.dart';
import 'package:calorie_tracker/features/home/data/home_repository.dart';
import 'package:calorie_tracker/features/home/models/home_item.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeProvider extends ChangeNotifier {
  HomeProvider({required this._repository});

  final HomeRepository _repository;

  HomeStatus _status = HomeStatus.initial;
  List<HomeItem> _items = const [];
  bool _isRefreshing = false;
  String? _errorMessage;
  bool _disposed = false;
  CancelToken? _activeRequest;

  HomeStatus get status => _status;
  List<HomeItem> get items => List.unmodifiable(_items);
  bool get isLoading => _status == HomeStatus.loading;
  bool get isRefreshing => _isRefreshing;
  bool get hasItems => _items.isNotEmpty;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      _safeNotifyListeners();
    }
  }

  Future<void> loadItems({bool silent = false}) async {
    _activeRequest?.cancel('Superseded by newer request');
    final cancelToken = CancelToken();
    _activeRequest = cancelToken;

    if (silent && _status == HomeStatus.loaded) {
      _isRefreshing = true;
      _errorMessage = null;
      _safeNotifyListeners();
    } else {
      _status = HomeStatus.loading;
      _errorMessage = null;
      _safeNotifyListeners();
    }

    final result = await _repository.fetchItems(cancelToken: cancelToken);
    if (_disposed || cancelToken.isCancelled) return;

    switch (result) {
      case Success(:final data):
        _items = List.of(data);
        _status = HomeStatus.loaded;
        _errorMessage = null;
      case Failure(:final exception):
        _errorMessage = exception.message;
        if (!(silent && _items.isNotEmpty)) {
          _status = HomeStatus.error;
        }
    }

    _isRefreshing = false;
    _safeNotifyListeners();
  }

  void _safeNotifyListeners() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _activeRequest?.cancel('Provider disposed');
    super.dispose();
  }
}
