import 'package:intl/intl.dart';

String formatPrice(String priceString) {
  if (priceString == '0' || priceString.isEmpty) return '0';
  
  double? price = double.tryParse(priceString);
  if (price == null) return priceString;

  final formatter = NumberFormat('#,###', 'en_US');
  return formatter.format(price);
}

String formatPercent(String percentString, String lang) {
  double? val = double.tryParse(percentString);
  if (val == null) return percentString;
  
  String formatted = val.abs().toStringAsFixed(2);
  if (val < 0) {
    return lang == 'fa' ? '-$formatted%' : '-$formatted%';
  } else {
    return lang == 'fa' ? '+$formatted%' : '+$formatted%';
  }
}