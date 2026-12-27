import 'package:intl/intl.dart';

abstract final class AppFormatters {
  static final NumberFormat _rupiah =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  static final DateFormat _date = DateFormat('d MMM yyyy', 'id_ID');

  static String rupiah(int value) => _rupiah.format(value);
  static String date(DateTime value) => _date.format(value);
}
