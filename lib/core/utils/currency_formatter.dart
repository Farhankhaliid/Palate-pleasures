import 'package:intl/intl.dart';
import 'package:nakhla_store/core/constants/app_constants.dart';

abstract final class CurrencyFormatter {
  static final NumberFormat _pkrNumber = NumberFormat('#,##0', 'en_US');

  static String formatPkr(int amountPkr) {
    final isNegative = amountPkr < 0;
    final formatted = _pkrNumber.format(amountPkr.abs());
    return '${isNegative ? '-' : ''}${AppConstants.currencySymbol} $formatted';
  }

  static int discountPercent(int regularPricePkr, int? salePricePkr) {
    if (salePricePkr == null ||
        regularPricePkr <= 0 ||
        salePricePkr >= regularPricePkr) {
      return 0;
    }
    return (((regularPricePkr - salePricePkr) / regularPricePkr) * 100).round();
  }
}
