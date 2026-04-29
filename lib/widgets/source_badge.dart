import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/collection.dart';

class SourceBadge extends StatelessWidget {
  final SourceType sourceType;

  const SourceBadge({
    super.key,
    required this.sourceType,
  });

  Color get _backgroundColor {
    switch (sourceType) {
      case SourceType.web:
        return AppTheme.webColor;
      case SourceType.bilibili:
        return AppTheme.bilibiliColor;
      case SourceType.xiaohongshu:
        return AppTheme.xiaohongshuColor;
    }
  }

  IconData get _icon {
    switch (sourceType) {
      case SourceType.web:
        return Icons.language;
      case SourceType.bilibili:
        return Icons.play_circle_filled;
      case SourceType.xiaohongshu:
        return Icons.book;
    }
  }

  String get _label {
    switch (sourceType) {
      case SourceType.web:
        return 'Web';
      case SourceType.bilibili:
        return 'Bilibili';
      case SourceType.xiaohongshu:
        return '小红书';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingSm,
        vertical: AppTheme.spacingXs,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _icon,
            size: 14,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            _label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
