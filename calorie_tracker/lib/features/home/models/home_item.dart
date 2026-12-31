import 'package:flutter/foundation.dart';

@immutable
class HomeItem {
  const HomeItem({
    required this.id,
    required this.title,
    this.subtitle = '',
  });

  final String id;
  final String title;
  final String subtitle;

  factory HomeItem.fromJson(Map<String, dynamic> json) {
    return HomeItem(
      id: (json['id'] ?? '').toString(),
      title: json['title'] as String? ?? 'Untitled',
      subtitle: json['subtitle'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
  };

  HomeItem copyWith({
    String? id,
    String? title,
    String? subtitle,
  }) {
    return HomeItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HomeItem &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            title == other.title &&
            subtitle == other.subtitle;
  }

  @override
  int get hashCode => Object.hash(id, title, subtitle);
}
