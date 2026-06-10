import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'src/app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
   initializeDateFormatting('ru_RU');
  runApp(const ToiZhyryApp());
}
