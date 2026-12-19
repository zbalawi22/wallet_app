import 'package:flutter/services.dart';

/// Key-value storage kept on the device by the native Android and iOS code.
class LocalStore {
  const LocalStore();

  static const _channel = MethodChannel('wallet_app/local_store');

  Future<String?> read(String key) =>
      _channel.invokeMethod<String>('read', {'key': key});

  Future<void> write(String key, String value) =>
      _channel.invokeMethod<void>('write', {'key': key, 'value': value});
}
