import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/call_bloc.dart';
import '../widgets/call_controls.dart';
import '../widgets/incoming_call_overlay.dart';
import '../../../../services/websocket/websocket_event.dart';

class CallScreen extends StatefulWidget {
  final String? callId;
  final String targetUserId;
  final String targetName;
  final String? targetAvatar;
  final String callType;
  final bool isIncoming;

  const CallScreen({
    super.key,
    this.callId,
    required this.targetUserId,
    required this.targetName,
    this.targetAvatar,
    required this.callType,
    required this.isIncoming,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  late CallBloc _callBloc;
  Timer? _callTimer;
  int _callDuration = 0;
  bool _isMuted = false;
  bool _isCameraOff = false;

  @override
  void initState() {
    super.initState();
    _callBloc = CallBloc();
    _callBloc.setTargetName(widget.targetName);

    if (!widget.isIncoming && widget.callId == null) {
      _callBloc.add(InitiateCall(
        targetUserId: widget.targetUserId,
        callType: widget.callType,
      ));
    }
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    _callBloc.close();
    super.dispose();
  }

  void _startTimer() {
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _callDuration++);
    });
  }

  String _formatDuration(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _callBloc,
      child: BlocConsumer<CallBloc, CallState>(
        listener: (context, state) {
          if (state is CallConnected) {
            _startTimer();
            setState(() {
              _isMuted = state.isMuted;
              _isCameraOff = state.isCameraOff;
            });
          } else if (state is CallEnded || state is CallIdle) {
            context.pop();
          }
        },
        builder: (context, state) {
          if (state is CallIncoming) {
            return IncomingCallOverlay(
              callerName: widget.targetName,
              callerAvatar: widget.targetAvatar,
              callType: widget.callType,
              onAccept: () {
                _callBloc.add(AcceptCall(
                  CallSignalEvent(
                    type: 'call.initiate',
                    senderId: widget.targetUserId,
                    data: {
                      'callId': state.callId,
                      'callerId': widget.targetUserId,
                      'callerName': widget.targetName,
                      'callType': widget.callType,
                    },
                  ),
                ));
              },
              onDecline: () {
                _callBloc.add(DeclineCall(state.callId));
              },
            );
          }

          return Scaffold(
            backgroundColor: AppColors.background,
            body: Stack(
              children: [
                _buildBackground(),
                Positioned(
                  top: 60,
                  left: 0,
                  right: 0,
                  child: _buildUserInfo(state),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _buildControls(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBackground() {
    if (widget.callType.toUpperCase() == 'VIDEO' && !_isCameraOff) {
      return Container(
        color: AppColors.surface,
        child: const Center(
          child: Icon(
            Icons.videocam,
            size: 100,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary,
            AppColors.background,
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfo(CallState state) {
    String statusText = 'Calling...';
    if (state is CallConnected) {
      statusText = _formatDuration(state.duration);
    } else if (state is CallOutgoing) {
      statusText = 'Calling...';
    } else if (state is CallIncoming) {
      statusText = 'Incoming...';
    }

    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: AppColors.primary,
          backgroundImage: widget.targetAvatar != null
              ? CachedNetworkImageProvider(widget.targetAvatar!)
              : null,
          child: widget.targetAvatar == null
              ? Text(
                  widget.targetName.isNotEmpty
                      ? widget.targetName[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    fontSize: 36,
                    color: Colors.white,
                  ),
                )
              : null,
        ),
        const SizedBox(height: 16),
        Text(
          widget.targetName,
          style: AppTextStyles.h2.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        Text(
          statusText,
          style: AppTextStyles.body2.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildControls() {
    return CallControls(
      isMuted: _isMuted,
      isCameraOff: _isCameraOff,
      isVideoCall: widget.callType.toUpperCase() == 'VIDEO',
      onToggleMute: () {
        _callBloc.add(ToggleMute());
        setState(() => _isMuted = !_isMuted);
      },
      onToggleCamera: () {
        _callBloc.add(ToggleCamera());
        setState(() => _isCameraOff = !_isCameraOff);
      },
      onSwitchCamera: () {
        _callBloc.add(SwitchCamera());
      },
      onEndCall: () {
        _callBloc.add(EndCall());
      },
    );
  }
}
