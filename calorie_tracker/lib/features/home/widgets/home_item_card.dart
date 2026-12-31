import 'package:material_ui/material_ui.dart';

import 'package:calorie_tracker/features/home/models/home_item.dart';

class HomeItemCard extends StatelessWidget {
  const HomeItemCard({
    super.key,
    required this.item,
    this.onTap,
  });

  final HomeItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card.outlined(
      child: ListTile(
        title: Text(item.title),
        subtitle: item.subtitle.isEmpty ? null : Text(item.subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
