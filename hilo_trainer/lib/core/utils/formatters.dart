import 'package:intl/intl.dart';

class AppFormatters {
  const AppFormatters._();

  static final DateFormat shortDate = DateFormat('dd MMM', 'fr');
  static final DateFormat longDate = DateFormat('d MMMM y', 'fr');

  static String percent(double value) => '${(value * 100).toStringAsFixed(0)} %';

  static String seconds(double milliseconds) =>
      '${(milliseconds / 1000).toStringAsFixed(2)} s';
}
