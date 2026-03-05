import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class OnlineIndicator extends StatelessWidget {
  final bool isOnline;
  final double size;
  final double indicatorSize;

  const OnlineIndicator({
    super.key,
    required this.isOnline,
    this.size = 40,
    this.indicatorSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.surface,
              width: 2,
            ),
          ),
        ),
        if (isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: indicatorSize,
              height: indicatorSize,
              decoration: BoxDecoration(
                color: AppColors.online,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.surface,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
