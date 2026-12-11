import 'package:flutter/material.dart';

import 'app/ielts_master_app.dart';
import 'core/state/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(IeltsMasterApp(state: AppState()));
}
