import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../../app/config/app_config.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../report_ui.dart';

/// STOMP signals after commit. REST supplies paginated history and retryable sends.
class ChatEvents with WidgetsBindingObserver {
  ChatEvents(this.id, this.onChange, this.onStatus);
  final String id;
  final VoidCallback onChange;
  final ValueChanged<String> onStatus;
  WebSocket? _socket;
  Timer? _pulse, _retry, _expiry, _refresh, _handshake;
  int _generation = 0;
  DateTime? _lastTyping;
  bool _ready = false, _online = false, _writing = false;
  String _buffer = '';

  void start() {
    if (!Get.isRegistered<SecureStorageService>()) return;
    WidgetsBinding.instance.addObserver(this);
    _connect();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _stop();
      _connect();
      onChange();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _stop();
    }
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stop();
  }

  void _stop() {
    _generation++;
    _ready = false;
    _buffer = '';
    _writing = false;
    _online = false;
    for (final timer in [_pulse, _retry, _expiry, _refresh, _handshake]) {
      timer?.cancel();
    }
    _socket?.close();
    _socket = null;
  }

  void _reconnect(int generation) {
    if (generation != _generation) return;
    _stop();
    onStatus('');
    _retry = Timer(const Duration(seconds: 12), _connect);
  }

  Future<void> _connect() async {
    final generation = ++_generation;
    try {
      final token = await Get.find<SecureStorageService>().accessToken;
      if (token == null || token.isEmpty || generation != _generation) return;
      final base = Uri.parse(AppConfig.baseUrl);
      final uri = base
          .resolve('/ws')
          .replace(scheme: base.scheme == 'https' ? 'wss' : 'ws');
      final socket = await WebSocket.connect(
        uri.toString(),
        protocols: ['v12.stomp'],
      );
      if (generation != _generation) {
        await socket.close();
        return;
      }
      _socket = socket;
      socket.pingInterval = const Duration(seconds: 25);
      _handshake = Timer(
        const Duration(seconds: 10),
        () => _reconnect(generation),
      );
      socket.listen(
        (raw) {
          if (generation != _generation) return;
          try {
            _buffer += raw is String ? raw : utf8.decode(raw as List<int>);
            if (_buffer.length > 1024 * 1024) {
              _reconnect(generation);
              return;
            }
            while (_buffer.contains('\x00')) {
              final end = _buffer.indexOf('\x00');
              final frame = _buffer
                  .substring(0, end)
                  .trimLeft()
                  .replaceAll('\r\n', '\n');
              _buffer = _buffer.substring(end + 1);
              _frame(frame, generation);
            }
          } catch (_) {
            _reconnect(generation);
          }
        },
        onError: (Object e) => _reconnect(generation),
        onDone: () => _reconnect(generation),
        cancelOnError: true,
      );
      final host = uri.host;
      socket.add(
        'CONNECT\naccept-version:1.2\nhost:$host\nAuthorization:Bearer $token\nheart-beat:0,0\n\n\x00',
      );
    } catch (_) {
      _reconnect(generation);
    }
  }

  void _frame(String frame, int generation) {
    if (frame.startsWith('ERROR')) {
      _reconnect(generation);
      return;
    }
    if (frame.startsWith('CONNECTED')) {
      _handshake?.cancel();
      _ready = true;
      for (final suffix in ['', '/receipts', '/typing']) {
        _socket?.add(
          'SUBSCRIBE\nid:chat$suffix\ndestination:/topic/conversations/$id$suffix\nack:auto\n\n\x00',
        );
      }
      _heartbeat(generation);
      _pulse = Timer.periodic(
        const Duration(seconds: 25),
        (_) => _heartbeat(generation),
      );
      onChange();
      return;
    }
    if (!frame.startsWith('MESSAGE')) return;
    final split = frame.indexOf('\n\n');
    if (split < 0) return;
    if (frame
        .substring(0, split)
        .split('\n')
        .contains('destination:/topic/conversations/$id/typing')) {
      final data = jsonDecode(frame.substring(split + 2));
      if (data['userId'] == myId) return;
      _writing = data['typing'] == true;
      _status();
      _expiry?.cancel();
      _expiry = Timer(const Duration(seconds: 5), () {
        _writing = false;
        _status();
      });
    } else {
      _refresh?.cancel();
      _refresh = Timer(const Duration(milliseconds: 250), onChange);
    }
  }

  void _status() => onStatus(
    _writing
        ? 'Typing…'
        : _online
        ? 'Online'
        : '',
  );
  void _send(String path, Map<String, dynamic> body) {
    final payload = jsonEncode(body);
    if (_ready) {
      _socket?.add(
        'SEND\ndestination:/app/$path\ncontent-type:application/json\n\n$payload\x00',
      );
    }
  }

  Future<void> _heartbeat(int generation) async {
    _send('presence', {});
    try {
      final response = await api.get('/api/conversations/$id/presence');
      if (generation != _generation) return;
      _online = response['data']['online'] == true;
      _status();
    } catch (_) {
      if (generation == _generation) {
        _online = false;
        _status();
      }
    }
  }

  void typing(String text) {
    final now = DateTime.now();
    if (_lastTyping != null &&
        text.isNotEmpty &&
        now.difference(_lastTyping!).inSeconds < 2) {
      return;
    }
    _lastTyping = text.isEmpty ? null : now;
    _send('conversations/$id/typing', {'typing': text.isNotEmpty});
  }
}
