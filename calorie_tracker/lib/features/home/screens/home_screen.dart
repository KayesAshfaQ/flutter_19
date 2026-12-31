import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:calorie_tracker/core/widgets/async_state_views.dart';
import 'package:calorie_tracker/features/home/data/home_repository.dart';
import 'package:calorie_tracker/features/home/providers/home_provider.dart';
import 'package:calorie_tracker/features/home/widgets/home_item_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.repository});

  final HomeRepository? repository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HomeProvider>(
      create: (context) {
        final provider = HomeProvider(
          repository: repository ?? context.read<HomeRepository>(),
        );
        unawaited(provider.loadItems());
        return provider;
      },
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HomeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Calorie Tracker')),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => context.read<HomeProvider>().loadItems(silent: true),
          child: switch (provider.status) {
            HomeStatus.initial || HomeStatus.loading when !provider.hasItems =>
              const Center(child: CircularProgressIndicator()),
            HomeStatus.error when !provider.hasItems => AppErrorView(
              message: provider.errorMessage ?? 'Could not load items.',
              onRetry: () => context.read<HomeProvider>().loadItems(),
            ),
            _ when !provider.hasItems => const AppEmptyView(
              title: 'Nothing here yet',
              subtitle: 'Pull to refresh or add your first item.',
            ),
            _ => ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: provider.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = provider.items[index];
                return HomeItemCard(
                  key: ValueKey(item.id),
                  item: item,
                );
              },
            ),
          },
        ),
      ),
    );
  }
}
