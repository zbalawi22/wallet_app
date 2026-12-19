import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme.dart';
import 'screens/load_error_screen.dart';
import 'screens/setup_screen.dart';
import 'screens/shell.dart';
import 'state/wallet.dart';
import 'state/wallet_scope.dart';

class WalletApp extends StatefulWidget {
  const WalletApp({super.key, required this.wallet});

  final Wallet wallet;

  @override
  State<WalletApp> createState() => _WalletAppState();
}

class _WalletAppState extends State<WalletApp> {
  @override
  void initState() {
    super.initState();
    widget.wallet.load();
  }

  @override
  Widget build(BuildContext context) => WalletScope(
    wallet: widget.wallet,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'محفظتي',
      theme: appTheme,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const _StartScreen(),
    ),
  );
}

/// Picks the first screen from the wallet's loading state.
class _StartScreen extends StatelessWidget {
  const _StartScreen();

  @override
  Widget build(BuildContext context) {
    final wallet = WalletScope.of(context);
    return switch (wallet.status) {
      WalletStatus.loading => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      WalletStatus.failed => LoadErrorScreen(onRetry: wallet.load),
      WalletStatus.ready =>
        wallet.needsSetup ? const SetupScreen() : const Shell(),
    };
  }
}
