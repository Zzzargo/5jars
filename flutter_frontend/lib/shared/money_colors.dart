import 'package:five_jars_ultra/shared/palette.dart';
import 'package:material_ui/material_ui.dart';

/// The colors of amounts of money, which [ColorScheme] has no roles for
class MoneyColors extends ThemeExtension<MoneyColors> {
  final Color balance;
  final Color moneyIn;
  final Color moneyOut;

  const MoneyColors({
    required this.balance,
    required this.moneyIn,
    required this.moneyOut,
  });

  static const dark = MoneyColors(
    balance: Palette.darkSecondary,
    moneyIn: Palette.darkSuccess,
    moneyOut: Palette.darkError,
  );

  static const light = MoneyColors(
    balance: Palette.lightSecondary,
    moneyIn: Palette.success,
    moneyOut: Palette.error,
  );

  static MoneyColors of(BuildContext context) =>
      Theme.of(context).extension<MoneyColors>()!;

  @override
  MoneyColors copyWith({Color? balance, Color? moneyIn, Color? moneyOut}) {
    return MoneyColors(
      balance: balance ?? this.balance,
      moneyIn: moneyIn ?? this.moneyIn,
      moneyOut: moneyOut ?? this.moneyOut,
    );
  }

  @override
  MoneyColors lerp(MoneyColors? other, double t) {
    if (other == null) return this;
    return MoneyColors(
      balance: Color.lerp(balance, other.balance, t)!,
      moneyIn: Color.lerp(moneyIn, other.moneyIn, t)!,
      moneyOut: Color.lerp(moneyOut, other.moneyOut, t)!,
    );
  }
}
