import 'dart:async';
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';
import '../../models/chat/chat_message.dart';
import '../api/token_storage.dart';

class ChatWebSocketService {
  static String get _baseUrl => dotenv.env['BASE_URL'] ?? '';
  WebSocketChannel? _channel;
  bool _isConnected = false;
  final Map<int, StreamSubscription> _subscriptions = {};
  final Map<int, StreamController<ChatMessage>> _messageControllers = {};
  final Map<int, int> _chatRoomUserIds = {};
  final Map<String, Completer<void>> _connectCompleters = {};
  int _subscriptionIdCounter = 0;
  final Map<int, String> _subscriptionIds = {};

  bool get isConnected => _isConnected;

  Stream<ChatMessage>? subscribeToMessages(int chatRoomId) {
    if (!_messageControllers.containsKey(chatRoomId)) {
      _messageControllers[chatRoomId] = StreamController<ChatMessage>.broadcast();
    }
    return _messageControllers[chatRoomId]!.stream;
  }

  String _createStompFrame(String command, Map<String, String> headers, [String? body]) {
    final buffer = StringBuffer();
    buffer.writeln(command);
    
    headers.forEach((key, value) {
      buffer.writeln('$key:$value');
    });
    
    buffer.writeln();
    
    if (body != null) {
      buffer.write(body);
    }
    
    buffer.write('\x00');
    
    return buffer.toString();
  }

  Map<String, dynamic>? _parseStompFrame(String frame) {
    final lines = frame.split('\n');
    if (lines.isEmpty) return null;

    final command = lines[0].trim();
    final headers = <String, String>{};
    String? body;

    int i = 1;
    while (i < lines.length && lines[i].trim().isNotEmpty) {
      final line = lines[i].trim();
      final colonIndex = line.indexOf(':');
      if (colonIndex > 0) {
        final key = line.substring(0, colonIndex);
        final value = line.substring(colonIndex + 1);
        headers[key] = value;
      }
      i++;
    }

    if (i < lines.length) {
      final bodyLines = lines.sublist(i + 1);
      body = bodyLines.join('\n').replaceAll('\x00', '').trim();
    }

    return {
      'command': command,
      'headers': headers,
      'body': body,
    };
  }

  Future<bool> connect() async {
    if (_isConnected && _channel != null) {
      return true;
    }

    // if (_isDummyMode) {
    //   _isConnected = true;
    //   return true;
    // }

    try {
      final token = TokenStorage.accessToken;
      if (token == null) {
        return false;
      }

      // BASE_URL에서 WebSocket URL 구성
      // https://api-root.3xhaust.dev -> wss://api-root.3xhaust.dev/ws/chat
      String wsUrl;
      if (_baseUrl.startsWith('https://')) {
        wsUrl = _baseUrl.replaceFirst('https://', 'wss://');
      } else if (_baseUrl.startsWith('http://')) {
        wsUrl = _baseUrl.replaceFirst('http://', 'ws://');
      } else {
        // BASE_URL이 이미 wss:// 또는 ws://로 시작하는 경우
        wsUrl = _baseUrl;
      }
      
      // /ws/chat 경로 추가
      if (!wsUrl.endsWith('/')) {
        wsUrl += '/';
      }
      if (!wsUrl.endsWith('/ws/chat')) {
        wsUrl += 'ws/chat';
      }
      
      final uri = Uri.parse(wsUrl);
      print('WebSocket 연결 시도: ${uri.toString()}');
      print('URI 구성 - scheme: ${uri.scheme}, host: ${uri.host}, port: ${uri.port}, path: ${uri.path}');

      final headers = <String, String>{
        'Authorization': 'Bearer $token',
      };

      try {
        _channel = IOWebSocketChannel.connect(
          uri,
          headers: headers,
        );
        print('WebSocket 채널 생성 완료');
      } catch (e, stackTrace) {
        print('WebSocket 연결 실패: $e');
        print('스택 트레이스: $stackTrace');
        _isConnected = false;
        return false;
      }

      final completer = Completer<void>();
      _connectCompleters['connect'] = completer;

      _channel!.stream.listen(
        (message) {
          _handleMessage(message);
        },
        onError: (error, stackTrace) {
          print('WebSocket 스트림 에러: $error');
          print('스택 트레이스: $stackTrace');
          _isConnected = false;
          if (!completer.isCompleted) {
            completer.completeError(error);
          }
        },
        onDone: () {
          _isConnected = false;
        },
        cancelOnError: false,
      );

      final connectFrame = _createStompFrame(
        'CONNECT',
        {
          'accept-version': '1.0,1.1,1.2',
          'host': uri.host,
          'Authorization': 'Bearer $token',
        },
      );

      _channel!.sink.add(connectFrame);

      try {
        await completer.future.timeout(Duration(seconds: 3));
        _isConnected = true;
        return true;
      } catch (e) {
        _isConnected = true;
        return true;
      }
      } catch (e, stackTrace) {
        print('WebSocket 연결 예외: $e');
        print('스택 트레이스: $stackTrace');
        _isConnected = false;
        return false;
      }
  }

  void _handleMessage(dynamic message) {
    try {
      final frameStr = message is String ? message : utf8.decode(message);
      final frame = _parseStompFrame(frameStr);
      
      if (frame == null) return;

      final command = frame['command'] as String;
      final headers = frame['headers'] as Map<String, String>;
      final body = frame['body'] as String?;

      switch (command) {
        case 'CONNECTED':
          _isConnected = true;
          final completer = _connectCompleters['connect'];
          if (completer != null && !completer.isCompleted) {
            completer.complete();
          }
          break;

        case 'MESSAGE':
          _handleStompMessage(headers, body);
          break;

        case 'ERROR':
          _isConnected = false;
          _connectCompleters['connect']?.completeError(Exception(body ?? 'STOMP 에러'));
          break;

        case 'RECEIPT':
          break;

        default:
          break;
      }
    } catch (e) {
    }
  }

  void _handleStompMessage(Map<String, String> headers, String? body) {
    try {
      if (body == null || body.isEmpty) return;

      final destination = headers['destination'];
      if (destination == null) return;

      final match = RegExp(r'/topic/chat/(\d+)').firstMatch(destination);
      if (match == null) return;

      final chatRoomId = int.parse(match.group(1)!);
      final data = jsonDecode(body);
      final currentUserId = _chatRoomUserIds[chatRoomId];
      if (currentUserId == null) return;

      final message = ChatMessage.fromJson(data, currentUserId);
      
      if (_messageControllers.containsKey(chatRoomId)) {
        _messageControllers[chatRoomId]!.add(message);
      }
    } catch (e) {
    }
  }

  void subscribeToChatRoom(int chatRoomId, int currentUserId) {
    // if (_isDummyMode) {
    //   return;
    // }

    if (!_isConnected || _channel == null) {
      return;
    }

    _chatRoomUserIds[chatRoomId] = currentUserId;

    if (_subscriptions.containsKey(chatRoomId)) {
      return;
    }

    final subscriptionId = 'sub-${++_subscriptionIdCounter}';
    _subscriptionIds[chatRoomId] = subscriptionId;

    final destination = '/topic/chat/$chatRoomId';
    
    final subscribeFrame = _createStompFrame(
      'SUBSCRIBE',
      {
        'id': subscriptionId,
        'destination': destination,
      },
    );

    _channel!.sink.add(subscribeFrame);
  }

  void unsubscribeFromChatRoom(int chatRoomId) {
    if (_channel == null) return;

    final subscriptionId = _subscriptionIds[chatRoomId];
    if (subscriptionId == null) return;

    final unsubscribeFrame = _createStompFrame(
      'UNSUBSCRIBE',
      {
        'id': subscriptionId,
      },
    );

    _channel!.sink.add(unsubscribeFrame);
    _subscriptionIds.remove(chatRoomId);
    _subscriptions.remove(chatRoomId);
    _chatRoomUserIds.remove(chatRoomId);
  }

  Future<bool> sendMessage(int chatRoomId, String message) async {
    // if (_isDummyMode) {
    //   return true;
    // }

    if (!_isConnected || _channel == null) {
      return false;
    }

    try {
      final payload = {
        'chatRoomId': chatRoomId,
        'message': message,
      };

      final sendFrame = _createStompFrame(
        'SEND',
        {
          'destination': '/app/send',
          'content-type': 'application/json',
        },
        jsonEncode(payload),
      );

      _channel!.sink.add(sendFrame);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> disconnect() async {
    final chatRoomIds = _subscriptionIds.keys.toList();
    for (final chatRoomId in chatRoomIds) {
      unsubscribeFromChatRoom(chatRoomId);
    }

    if (_channel != null && _isConnected) {
      final disconnectFrame = _createStompFrame('DISCONNECT', {});
      _channel!.sink.add(disconnectFrame);
    }

    for (final controller in _messageControllers.values) {
      await controller.close();
    }
    _messageControllers.clear();

    await _channel?.sink.close();
    _channel = null;
    _isConnected = false;
  }

  Future<bool> reconnect() async {
    await disconnect();
    await Future.delayed(Duration(seconds: 1));
    return await connect();
  }
}
