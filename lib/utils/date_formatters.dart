import 'package:intl/intl.dart';

String formatDate(DateTime date) => DateFormat('d MMM y', 'tr_TR').format(date);

String formatDateTime(DateTime date) =>
    DateFormat('d MMM y, HH:mm', 'tr_TR').format(date);

String newId(String prefix) =>
    '$prefix-${DateTime.now().microsecondsSinceEpoch}';
