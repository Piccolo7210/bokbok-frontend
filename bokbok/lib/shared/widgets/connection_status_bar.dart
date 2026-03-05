import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../services/websocket/websocket_bloc.dart';

class ConnectionStatusBar extends StatelessWidget {
  const ConnectionStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WebSocketBloc, WebSocketBlocState>(
      builder: (context, state) {
        if (state is WebSocketConnected) {
          return const SizedBox.shrink();
        }

        String message;
        Color color;

        if (state is WebSocketConnecting) {
          message = 'Connecting...';
          color   = AppColors.away;
        } else if (state is WebSocketDisconnected ||
            state is WebSocketError) {
          message = 'Reconnecting...';
          color   = AppColors.error;
        } else {
          return const SizedBox.shrink();
        }

        return Container(
          width:   double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 4),
          color:   color.withOpacity(0.9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 10,
                height: 10,
                child: CircularProgressIndicator(
                  color:       Colors.white,
                  strokeWidth: 1.5,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                message,
                style: const TextStyle(
                  color:    Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}