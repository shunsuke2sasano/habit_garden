import 'package:intl/intl.dart';

class DateKey {
  static final DateFormat _fmt = DateFormat('yyyy-MM-dd');

  static String fromDate(DateTime date) => _fmt.format(date);

  static String today() => _fmt.format(DateTime.now());
}
