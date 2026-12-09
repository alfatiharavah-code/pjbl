import 'package:flutter/material.dart';
import '../config/api_config.dart';
import '../constants/app_colors.dart';

class AppAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double radius;
  final bool isOnline;

  const AppAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.radius = 20,
    this.isOnline = false,
  });

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = ApiConfig.resolveUrl(imageUrl);
    final hasImage = resolvedUrl != null;

    return Stack(
      children: [
        CircleAvatar(
          radius: radius,
          backgroundColor: AppColors.raised,
          backgroundImage: hasImage ? NetworkImage(resolvedUrl) : null,
          child: hasImage
              ? null
              : Text(
                  _initials,
                  style: TextStyle(
                    fontSize: radius * 0.72,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
        ),
        if (isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: radius * 0.6,
              height: radius * 0.6,
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}
