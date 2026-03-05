import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../services/webrtc/webrtc_service.dart';
import '../../../../services/websocket/websocket_service.dart';
import '../../../../services/websocket/websocket_event.dart';

// Events
abstract class CallEvent extends Equatable {
  const CallEvent();

  @override
  List<Object?> get props => [];
}

class InitiateCall extends CallEvent {
  final String targetUserId;
  final String callType;

  const InitiateCall({required this.targetUserId, required this.callType});

  @override
  List<Object?> get props => [targetUserId, callType];
}

class AcceptCall extends CallEvent {
  final CallSignalEvent signal;

  const AcceptCall(this.signal);

  @override
  List<Object?> get props => [signal];
}

class DeclineCall extends CallEvent {
  final String callId;

  const DeclineCall(this.callId);

  @override
  List<Object?> get props => [callId];
}

class EndCall extends CallEvent {}

class ToggleMute extends CallEvent {}

class ToggleCamera extends CallEvent {}

class SwitchCamera extends CallEvent {}

class CallSignalReceived extends CallEvent {
  final CallSignalEvent signal;

  const CallSignalReceived(this.signal);

  @override
  List<Object?> get props => [signal];
}

class IceCandidateReceived extends CallEvent {
  final Map<String, dynamic> candidate;

  const IceCandidateReceived(this.candidate);

  @override
  List<Object?> get props => [candidate];
}

// States
abstract class CallState extends Equatable {
  const CallState();

  @override
  List<Object?> get props => [];
}

class CallIdle extends CallState {}

class CallOutgoing extends CallState {
  final String targetName;
  final String callType;

  const CallOutgoing({required this.targetName, required this.callType});

  @override
  List<Object?> get props => [targetName, callType];
}

class CallIncoming extends CallState {
  final String callerName;
  final String? callerAvatar;
  final String callType;
  final String callId;

  const CallIncoming({
    required this.callerName,
    this.callerAvatar,
    required this.callType,
    required this.callId,
  });

  @override
  List<Object?> get props => [callerName, callerAvatar, callType, callId];
}

class CallConnected extends CallState {
  final bool isMuted;
  final bool isCameraOff;
  final String callType;
  final int duration;

  const CallConnected({
    required this.isMuted,
    required this.isCameraOff,
    required this.callType,
    this.duration = 0,
  });

  CallConnected copyWith({
    bool? isMuted,
    bool? isCameraOff,
    String? callType,
    int? duration,
  }) {
    return CallConnected(
      isMuted: isMuted ?? this.isMuted,
      isCameraOff: isCameraOff ?? this.isCameraOff,
      callType: callType ?? this.callType,
      duration: duration ?? this.duration,
    );
  }

  @override
  List<Object?> get props => [isMuted, isCameraOff, callType, duration];
}

class CallEnded extends CallState {
  final int duration;

  const CallEnded(this.duration);

  @override
  List<Object?> get props => [duration];
}

class CallError extends CallState {
  final String message;

  const CallError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class CallBloc extends Bloc<CallEvent, CallState> {
  final WebRTCService _webrtcService = WebRTCService.instance;
  final WebSocketService _wsService = WebSocketService.instance;
  
  String? _currentCallId;
  String? _currentTargetUserId;
  String? _currentCallType;
  String? _currentTargetName;
  DateTime? _callStartTime;

  CallBloc() : super(CallIdle()) {
    on<InitiateCall>(_onInitiateCall);
    on<AcceptCall>(_onAcceptCall);
    on<DeclineCall>(_onDeclineCall);
    on<EndCall>(_onEndCall);
    on<ToggleMute>(_onToggleMute);
    on<ToggleCamera>(_onToggleCamera);
    on<SwitchCamera>(_onSwitchCamera);
    on<CallSignalReceived>(_onCallSignalReceived);
    on<IceCandidateReceived>(_onIceCandidateReceived);
  }

  Future<void> _onInitiateCall(
    InitiateCall event,
    Emitter<CallState> emit,
  ) async {
    try {
      _currentTargetUserId = event.targetUserId;
      _currentCallType = event.callType;

      emit(CallOutgoing(
        targetName: _currentTargetName ?? 'User',
        callType: event.callType,
      ));

      // Initialize local stream
      final isVideo = event.callType == 'VIDEO';
      await _webrtcService.initLocalStream(isVideo);
      await _webrtcService.createPeerConnection(isVideo);

      // Create offer
      final offer = await _webrtcService.createOffer();

      // Send call signal via WebSocket
      _wsService.sendCallSignal({
        'type': 'call.initiate',
        'targetUserId': event.targetUserId,
        'callType': event.callType,
        'sdp': {
          'type': offer.type,
          'sdp': offer.sdp,
        },
      });

      // Listen for ICE candidates
      _webrtcService.iceCandidateStream.listen((candidate) {
        _wsService.sendCallSignal({
          'type': 'call.ice',
          'targetUserId': event.targetUserId,
          'candidate': {
            'candidate': candidate.candidate,
            'sdpMid': candidate.sdpMid,
            'sdpMLineIndex': candidate.sdpMLineIndex,
          },
        });
      });
    } catch (e) {
      emit(CallError(e.toString()));
    }
  }

  Future<void> _onAcceptCall(
    AcceptCall event,
    Emitter<CallState> emit,
  ) async {
    try {
      final signal = event.signal;
      _currentCallId = signal.data['callId'] as String?;
      _currentTargetUserId = signal.data['callerId'] as String?;
      _currentCallType = signal.data['callType'] as String?;

      final isVideo = _currentCallType == 'VIDEO';

      // Initialize local stream
      await _webrtcService.initLocalStream(isVideo);
      await _webrtcService.createPeerConnection(isVideo);

      // Handle offer from caller
      final sdp = signal.data['sdp'] as Map<String, dynamic>?;
      if (sdp != null) {
        await _webrtcService.handleOffer(sdp);
      }

      // Create answer
      final answer = await _webrtcService.createAnswer();

      // Send accepted signal
      _wsService.sendCallSignal({
        'type': 'call.accepted',
        'callId': _currentCallId,
        'sdp': {
          'type': answer.type,
          'sdp': answer.sdp,
        },
      });

      _callStartTime = DateTime.now();
      emit(CallConnected(
        isMuted: false,
        isCameraOff: !isVideo,
        callType: _currentCallType!,
      ));
    } catch (e) {
      emit(CallError(e.toString()));
    }
  }

  Future<void> _onDeclineCall(
    DeclineCall event,
    Emitter<CallState> emit,
  ) async {
    _wsService.sendCallSignal({
      'type': 'call.declined',
      'callId': event.callId,
    });
    await _webrtcService.hangUp();
    emit(CallIdle());
  }

  Future<void> _onEndCall(
    EndCall event,
    Emitter<CallState> emit,
  ) async {
    int duration = 0;
    if (_callStartTime != null) {
      duration = DateTime.now().difference(_callStartTime!).inSeconds;
    }

    if (_currentCallId != null) {
      _wsService.sendCallSignal({
        'type': 'call.end',
        'callId': _currentCallId,
      });
    }

    await _webrtcService.hangUp();
    
    _currentCallId = null;
    _currentTargetUserId = null;
    _currentCallType = null;
    _callStartTime = null;

    emit(CallEnded(duration));
  }

  void _onToggleMute(
    ToggleMute event,
    Emitter<CallState> emit,
  ) {
    _webrtcService.toggleMute();
    
    final currentState = state;
    if (currentState is CallConnected) {
      emit(currentState.copyWith(isMuted: !currentState.isMuted));
    }
  }

  void _onToggleCamera(
    ToggleCamera event,
    Emitter<CallState> emit,
  ) {
    _webrtcService.toggleCamera();
    
    final currentState = state;
    if (currentState is CallConnected) {
      emit(currentState.copyWith(isCameraOff: !currentState.isCameraOff));
    }
  }

  Future<void> _onSwitchCamera(
    SwitchCamera event,
    Emitter<CallState> emit,
  ) async {
    await _webrtcService.switchCamera();
  }

  Future<void> _onCallSignalReceived(
    CallSignalReceived event,
    Emitter<CallState> emit,
  ) async {
    final signal = event.signal;
    
    switch (signal.type) {
      case 'call.initiate':
        // Incoming call
        emit(CallIncoming(
          callerName: signal.data['callerName'] ?? 'Unknown',
          callerAvatar: signal.data['callerAvatar'],
          callType: signal.data['callType'] ?? 'VOICE',
          callId: signal.data['callId'] ?? '',
        ));
        break;

      case 'call.accepted':
        // Call accepted
        final sdp = signal.data['sdp'] as Map<String, dynamic>?;
        if (sdp != null) {
          await _webrtcService.handleAnswer(sdp);
        }
        _callStartTime = DateTime.now();
        emit(CallConnected(
          isMuted: false,
          isCameraOff: _currentCallType != 'VIDEO',
          callType: _currentCallType ?? 'VOICE',
        ));
        break;

      case 'call.declined':
      case 'call.end':
        await _webrtcService.hangUp();
        emit(CallIdle());
        break;

      case 'call.offer':
        final sdp = signal.data['sdp'] as Map<String, dynamic>?;
        if (sdp != null) {
          await _webrtcService.handleOffer(sdp);
        }
        final answer = await _webrtcService.createAnswer();
        _wsService.sendCallSignal({
          'type': 'call.answer',
          'callId': _currentCallId,
          'sdp': {
            'type': answer.type,
            'sdp': answer.sdp,
          },
        });
        break;

      case 'call.answer':
        final sdp = signal.data['sdp'] as Map<String, dynamic>?;
        if (sdp != null) {
          await _webrtcService.handleAnswer(sdp);
        }
        break;
    }
  }

  Future<void> _onIceCandidateReceived(
    IceCandidateReceived event,
    Emitter<CallState> emit,
  ) async {
    await _webrtcService.handleIceCandidate(event.candidate);
  }

  void setTargetName(String name) {
    _currentTargetName = name;
  }
}
