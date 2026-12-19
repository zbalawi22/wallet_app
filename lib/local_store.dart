import 'package:flutter/services.dart';

class LocalStore {
  static const _channel = MethodChannel('wallet_app/local_store');

  static Future<String?> read(String key) =>
      _channel.invokeMethod<String>('read', {'key': key});

  static Future<void> write(String key, String value) =>
      _channel.invokeMethod<void>('write', {'key': key, 'value': value});
}
