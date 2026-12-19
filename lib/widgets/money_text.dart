import 'package:flutter/material.dart';

import '../core/formatters.dart';

/// An amount on one line that shrinks when it doesn't fit.
class MoneyText extends StatelessWidget {
  const MoneyText(this.amount, {super.key, this.prefix = '', this.style});

  final double amount;
  final String prefix;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text('$prefix${formatMoney(amount)}', style: style),
  );
}
