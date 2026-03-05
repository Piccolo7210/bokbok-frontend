import 'dart:async';
import 'dart:convert';
import 'package:stomp_dart_client/stomp_dart_client.dart';
import '../../core/constants/app_constants.dart';
import '../../core/storage/secure_storage.dart';
import 'websocket_event.dart';

class WebSocketService {
  WebSocketService._();
  static final WebSocketService instance = WebSocketService._();

  StompClient? _client;
  bool _isConnected = false;
  bool _isConnecting = false;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 10;
  static const Duration _reconnectDelay = Duration(seconds: 3);

  // ── Stream Controllers ────────────────────────────────────────

  final _statusController =
      StreamController<WebSocketStatus>.broadcast();
  final _messageController =
      StreamController<IncomingMessage>.broadcast();
  final _typingController =
      StreamController<TypingEvent>.broadcast();
  final _messageStatusController =
      StreamController<MessageStatusEvent>.broadcast();
  final _callSignalController =
      StreamController<CallSignalEvent>.broadcast();

  // ── Public Streams ────────────────────────────────────────────

  Stream<WebSocketStatus> get statusStream =>
      _statusController.stream;
  Stream<IncomingMessage> get messageStream =>
      _messageController.stream;
  Stream<TypingEvent> get typingStream =>
      _typingController.stream;
  Stream<MessageStatusEvent> get messageStatusStream =>
      _messageStatusController.stream;
  Stream<CallSignalEvent> get callSignalStream =>
      _callSignalController.stream;

  bool get isConnected => _isConnected;

  // ── Connect ───────────────────────────────────────────────────

  Future<void> connect() async {
    if (_isConnected || _isConnecting) return;

    final token = await SecureStorage.instance.getAccessToken();
    if (token == null) return;

    _isConnecting = true;
    _statusController.add(WebSocketStatus.connecting);

    _client = StompClient(
      config: StompConfig.sockJS(
        url: AppConstants.wsUrl,
        onConnect: _onConnect,
        onDisconnect: _onDisconnect,
        onStompError: _onStompError,
        onWebSocketError: _onWebSocketError,
        stompConnectHeaders: {
          'Authorization': 'Bearer $token',
        },
        webSocketConnectHeaders: {
          'Authorization': 'Bearer $token',
        },
        heartbeatIncoming: const Duration(seconds: 10),
        heartbeatOutgoing: const Duration(seconds: 10),
        reconnectDelay: Duration.zero, // We handle reconnect manually
      ),
    );

    _client!.activate();
  }

  // ── On Connected ──────────────────────────────────────────────

  void _onConnect(StompFrame frame) {
    _isConnected  = true;
    _isConnecting = false;
    _reconnectAttempts = 0;
    _statusController.add(WebSocketStatus.connected);

    // Subscribe to all queues
    _subscribeToMessages();
    _subscribeToTyping();
    _subscribeToMessageStatus();
    _subscribeToCallSignals();

    // Mark pending messages as delivered
    _sendDeliveredAck();
  }

  // ── Subscriptions ─────────────────────────────────────────────

  void _subscribeToMessages() {
    _client?.subscribe(
      destination: '/user/queue/messages',
      callback: (frame) {
        try {
          if (frame.body == null) return;
          final json = jsonDecode(frame.body!) as Map<String, dynamic>;
          _messageController.add(IncomingMessage.fromJson(json));
        } catch (e) {
          // Ignore parse errors
        }
      },
    );
  }

  void _subscribeToTyping() {
    _client?.subscribe(
      destination: '/user/queue/typing',
      callback: (frame) {
        try {
          if (frame.body == null) return;
          final json = jsonDecode(frame.body!) as Map<String, dynamic>;
          _typingController.add(TypingEvent.fromJson(json));
        } catch (e) {
          // Ignore parse errors
        }
      },
    );
  }

  void _subscribeToMessageStatus() {
    _client?.subscribe(
      destination: '/user/queue/message-status',
      callback: (frame) {
        try {
          if (frame.body == null) return;
          final json = jsonDecode(frame.body!) as Map<String, dynamic>;
          _messageStatusController
              .add(MessageStatusEvent.fromJson(json));
        } catch (e) {
          // Ignore parse errors
        }
      },
    );
  }

  void _subscribeToCallSignals() {
    _client?.subscribe(
      destination: '/user/queue/call',
      callback: (frame) {
        try {
          if (frame.body == null) return;
          final json = jsonDecode(frame.body!) as Map<String, dynamic>;
          _callSignalController.add(CallSignalEvent.fromJson(json));
        } catch (e) {
          // Ignore parse errors
        }
      },
    );
  }

  // ── Send Messages ─────────────────────────────────────────────

  void sendMessage({
    required String receiverId,
    required String type,
    String? content,
    String? mediaUrl,
    int? mediaDuration,
  }) {
    if (!_isConnected) return;

    final payload = {
      'receiverId': receiverId,
      'type':       type,
      if (content != null)       'content':       content,
      if (mediaUrl != null)      'mediaUrl':      mediaUrl,
      if (mediaDuration != null) 'mediaDuration': mediaDuration,
    };

    _client?.send(
      destination: '/app/chat.send',
      body:        jsonEncode(payload),
    );
  }

  void sendTyping({
    required String receiverId,
    required String conversationId,
    required bool isTyping,
  }) {
    if (!_isConnected) return;

    _client?.send(
      destination: '/app/chat.typing',
      body: jsonEncode({
        'receiverId':     receiverId,
        'conversationId': conversationId,
        'typing':         isTyping,
      }),
    );
  }

  void sendCallSignal(Map<String, dynamic> signal) {
    if (!_isConnected) return;

    _client?.send(
      destination: '/app/call.signal',
      body:        jsonEncode(signal),
    );
  }

  void _sendDeliveredAck() {
    _client?.send(
      destination: '/app/chat.delivered',
      body:        jsonEncode({}),
    );
  }

  // ── Disconnect ────────────────────────────────────────────────

  void _onDisconnect(StompFrame frame) {
    _isConnected  = false;
    _isConnecting = false;
    _statusController.add(WebSocketStatus.disconnected);
    _scheduleReconnect();
  }

  void _onStompError(StompFrame frame) {
    _isConnected  = false;
    _isConnecting = false;
    _statusController.add(WebSocketStatus.error);
    _scheduleReconnect();
  }

  void _onWebSocketError(dynamic error) {
    _isConnected  = false;
    _isConnecting = false;
    _statusController.add(WebSocketStatus.error);
    _scheduleReconnect();
  }

  // ── Auto Reconnect ────────────────────────────────────────────

  void _scheduleReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(_reconnectDelay, () async {
      _reconnectAttempts++;
      await connect();
    });
  }

  // ── Disconnect Manually ───────────────────────────────────────

  void disconnect() {
    _reconnectTimer?.cancel();
    _reconnectAttempts = _maxReconnectAttempts; // Stop reconnecting
    _client?.deactivate();
    _isConnected  = false;
    _isConnecting = false;
    _statusController.add(WebSocketStatus.disconnected);
  }

  // ── Dispose ───────────────────────────────────────────────────

  void dispose() {
    disconnect();
    _statusController.close();
    _messageController.close();
    _typingController.close();
    _messageStatusController.close();
    _callSignalController.close();
  }
}