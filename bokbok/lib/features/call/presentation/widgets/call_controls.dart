import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class CallControls extends StatelessWidget {
  final bool isMuted;
  final bool isCameraOff;
  final bool isVideoCall;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleCamera;
  final VoidCallback onSwitchCamera;
  final VoidCallback onEndCall;

  const CallControls({
    super.key,
    required this.isMuted,
    required this.isCameraOff,
    required this.isVideoCall,
    required this.onToggleMute,
    required this.onToggleCamera,
    required this.onSwitchCamera,
    required this.onEndCall,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Mute button
          _buildControlButton(
            icon: isMuted ? Icons.mic_off : Icons.mic,
            label: isMuted ? 'Unmute' : 'Mute',
            isActive: !isMuted,
            onTap: onToggleMute,
          ),
          // Camera button (only for video calls)
          if (isVideoCall)
            _buildControlButton(
              icon: isCameraOff ? Icons.videocam_off : Icons.videocam,
              label: isCameraOff ? 'Start Video' : 'Stop Video',
              isActive: !isCameraOff,
              onTap: onToggleCamera,
            ),
          // Switch camera button (only for video calls)
          if (isVideoCall)
            _buildControlButton(
              icon: Icons.cameraswitch,
              label: 'Switch',
              isActive: true,
              onTap: onSwitchCamera,
            ),
          // End call button
          _buildControlButton(
            icon: Icons.call_end,
            label: 'End',
            isActive: false,
            isEndCall: true,
            onTap: onEndCall,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    bool isEndCall = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isEndCall
                  ? AppColors.error
                  : (isActive ? AppColors.surface : AppColors.surfaceLight),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isEndCall
                  ? Colors.white
                  : (isActive ? AppColors.textPrimary : AppColors.textSecondary),
              size: 28,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: isEndCall ? AppColors.error : AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
