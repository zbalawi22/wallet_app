import 'package:wallet_app/data/local_store.dart';

/// Keeps values in memory, so a second wallet can reload what one saved.
class FakeStore implements LocalStore {
  FakeStore([Map<String, String>? values]) : values = values ?? {};

  final Map<String, String> values;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}
