import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class MessageStatusIcon extends StatelessWidget {
  final String status;
  final double size;

  const MessageStatusIcon({
    super.key,
    required this.status,
    this.size = 14,
  });

  @override
  Widget build(BuildContext context) {
    switch (status.toUpperCase()) {
      case 'SENDING':
        return SizedBox(
          width: size,
          height: size,
          child: const CircularProgressIndicator(
            strokeWidth: 1.5,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.sent),
          ),
        );
      case 'SENT':
        return Icon(
          Icons.check,
          size: size,
          color: AppColors.sent,
        );
      case 'DELIVERED':
        return Icon(
          Icons.done_all,
          size: size,
          color: AppColors.delivered,
        );
      case 'READ':
        return Icon(
          Icons.done_all,
          size: size,
          color: AppColors.read,
        );
      case 'FAILED':
        return Icon(
          Icons.error_outline,
          size: size,
          color: AppColors.error,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
