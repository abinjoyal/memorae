import 'package:flutter/material.dart';

/// Available icon options for custom folders.
class FolderIconOption {
  const FolderIconOption({
    required this.key,
    required this.label,
    required this.icon,
  });

  final String key;
  final String label;
  final IconData icon;
}

/// Maps stored folder `iconKey` strings to Material [IconData].
abstract final class FolderIconMapper {
  static const List<FolderIconOption> options = [
    FolderIconOption(key: 'folder', label: 'General', icon: Icons.folder_outlined),
    FolderIconOption(key: 'badge', label: 'IDs', icon: Icons.badge_outlined),
    FolderIconOption(key: 'home', label: 'Home', icon: Icons.home_outlined),
    FolderIconOption(key: 'health', label: 'Health', icon: Icons.medical_services_outlined),
    FolderIconOption(key: 'finance', label: 'Finance', icon: Icons.account_balance_outlined),
    FolderIconOption(key: 'travel', label: 'Travel', icon: Icons.flight_outlined),
    FolderIconOption(key: 'school', label: 'Education', icon: Icons.school_outlined),
    FolderIconOption(key: 'work', label: 'Work', icon: Icons.work_outline),
  ];

  static IconData fromKey(String key) {
    for (final option in options) {
      if (option.key == key) return option.icon;
    }
    return Icons.folder_outlined;
  }
}
