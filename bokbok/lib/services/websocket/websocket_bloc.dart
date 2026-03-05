import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'websocket_event.dart';
import 'websocket_service.dart';

// ── Events ────────────────────────────────────────────────────

abstract class WebSocketBlocEvent extends Equatable {
  const WebSocketBlocEvent();
  @override
  List<Object?> get props => [];
}

class WebSocketConnect extends WebSocketBlocEvent {
  const WebSocketConnect();
}

class WebSocketDisconnect extends WebSocketBlocEvent {
  const WebSocketDisconnect();
}

class WebSocketStatusChanged extends WebSocketBlocEvent {
  final WebSocketStatus status;
  const WebSocketStatusChanged(this.status);
  @override
  List<Object?> get props => [status];
}

class WebSocketMessageReceived extends WebSocketBlocEvent {
  final IncomingMessage message;
  const WebSocketMessageReceived(this.message);
  @override
  List<Object?> get props => [message];
}

class WebSocketTypingReceived extends WebSocketBlocEvent {
  final TypingEvent event;
  const WebSocketTypingReceived(this.event);
  @override
  List<Object?> get props => [event];
}

class WebSocketMessageStatusReceived extends WebSocketBlocEvent {
  final MessageStatusEvent event;
  const WebSocketMessageStatusReceived(this.event);
  @override
  List<Object?> get props => [event];
}

class WebSocketCallSignalReceived extends WebSocketBlocEvent {
  final CallSignalEvent event;
  const WebSocketCallSignalReceived(this.event);
  @override
  List<Object?> get props => [event];
}

// ── States ────────────────────────────────────────────────────

abstract class WebSocketBlocState extends Equatable {
  const WebSocketBlocState();
  @override
  List<Object?> get props => [];
}

class WebSocketIdle extends WebSocketBlocState {
  const WebSocketIdle();
}

class WebSocketConnecting extends WebSocketBlocState {
  const WebSocketConnecting();
}

class WebSocketConnected extends WebSocketBlocState {
  const WebSocketConnected();
}

class WebSocketDisconnected extends WebSocketBlocState {
  const WebSocketDisconnected();
}

class WebSocketError extends WebSocketBlocState {
  const WebSocketError();
}

class WebSocketMessageState extends WebSocketBlocState {
  final IncomingMessage message;
  const WebSocketMessageState(this.message);
  @override
  List<Object?> get props => [message];
}

class WebSocketTypingState extends WebSocketBlocState {
  final TypingEvent event;
  const WebSocketTypingState(this.event);
  @override
  List<Object?> get props => [event];
}

class WebSocketMessageStatusState extends WebSocketBlocState {
  final MessageStatusEvent event;
  const WebSocketMessageStatusState(this.event);
  @override
  List<Object?> get props => [event];
}

class WebSocketCallSignalState extends WebSocketBlocState {
  final CallSignalEvent event;
  const WebSocketCallSignalState(this.event);
  @override
  List<Object?> get props => [event];
}

// ── BLoC ──────────────────────────────────────────────────────

class WebSocketBloc
    extends Bloc<WebSocketBlocEvent, WebSocketBlocState> {
  final WebSocketService _service = WebSocketService.instance;

  StreamSubscription? _statusSub;
  StreamSubscription? _messageSub;
  StreamSubscription? _typingSub;
  StreamSubscription? _statusEventSub;
  StreamSubscription? _callSub;

  WebSocketBloc() : super(const WebSocketIdle()) {
    on<WebSocketConnect>(_onConnect);
    on<WebSocketDisconnect>(_onDisconnect);
    on<WebSocketStatusChanged>(_onStatusChanged);
    on<WebSocketMessageReceived>(_onMessageReceived);
    on<WebSocketTypingReceived>(_onTypingReceived);
    on<WebSocketMessageStatusReceived>(_onMessageStatusReceived);
    on<WebSocketCallSignalReceived>(_onCallSignalReceived);
  }

  Future<void> _onConnect(
    WebSocketConnect event,
    Emitter<WebSocketBlocState> emit,
  ) async {
    emit(const WebSocketConnecting());
    await _service.connect();
    _listenToStreams();
  }

  void _listenToStreams() {
    _statusSub = _service.statusStream.listen((status) {
      add(WebSocketStatusChanged(status));
    });

    _messageSub = _service.messageStream.listen((msg) {
      add(WebSocketMessageReceived(msg));
    });

    _typingSub = _service.typingStream.listen((event) {
      add(WebSocketTypingReceived(event));
    });

    _statusEventSub = _service.messageStatusStream.listen((event) {
      add(WebSocketMessageStatusReceived(event));
    });

    _callSub = _service.callSignalStream.listen((event) {
      add(WebSocketCallSignalReceived(event));
    });
  }

  Future<void> _onDisconnect(
    WebSocketDisconnect event,
    Emitter<WebSocketBlocState> emit,
  ) async {
    _service.disconnect();
    _cancelSubscriptions();
    emit(const WebSocketDisconnected());
  }

  void _onStatusChanged(
    WebSocketStatusChanged event,
    Emitter<WebSocketBlocState> emit,
  ) {
    switch (event.status) {
      case WebSocketStatus.connecting:
        emit(const WebSocketConnecting());
        break;
      case WebSocketStatus.connected:
        emit(const WebSocketConnected());
        break;
      case WebSocketStatus.disconnected:
        emit(const WebSocketDisconnected());
        break;
      case WebSocketStatus.error:
        emit(const WebSocketError());
        break;
    }
  }

  void _onMessageReceived(
    WebSocketMessageReceived event,
    Emitter<WebSocketBlocState> emit,
  ) {
    emit(WebSocketMessageState(event.message));
  }

  void _onTypingReceived(
    WebSocketTypingReceived event,
    Emitter<WebSocketBlocState> emit,
  ) {
    emit(WebSocketTypingState(event.event));
  }

  void _onMessageStatusReceived(
    WebSocketMessageStatusReceived event,
    Emitter<WebSocketBlocState> emit,
  ) {
    emit(WebSocketMessageStatusState(event.event));
  }

  void _onCallSignalReceived(
    WebSocketCallSignalReceived event,
    Emitter<WebSocketBlocState> emit,
  ) {
    emit(WebSocketCallSignalState(event.event));
  }

  void _cancelSubscriptions() {
    _statusSub?.cancel();
    _messageSub?.cancel();
    _typingSub?.cancel();
    _statusEventSub?.cancel();
    _callSub?.cancel();
  }

  @override
  Future<void> close() {
    _cancelSubscriptions();
    return super.close();
  }
}