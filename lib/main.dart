import 'package:flutter/material.dart';

import 'app.dart';
import 'state/wallet.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(WalletApp(wallet: Wallet()));
}
