import 'package:flutter/widgets.dart';

import 'wallet.dart';

/// Makes the [Wallet] available to every screen below it.
class WalletScope extends InheritedNotifier<Wallet> {
  const WalletScope({super.key, required Wallet wallet, required super.child})
    : super(notifier: wallet);

  /// Returns the wallet and rebuilds [context] whenever it changes.
  static Wallet of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WalletScope>()!.notifier!;

  /// Returns the wallet without listening, for use in callbacks.
  static Wallet read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<WalletScope>()!.notifier!;
}
