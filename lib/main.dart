import 'package:flutter/widgets.dart';

import 'data/local_store_factory.dart';
import 'data/memory_local_store.dart';
import 'data/local_store.dart';
import 'mvp_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LocalStore store;
  try {
    store = await createLocalStore();
  } catch (error) {
    debugPrint('Persistent local store unavailable: $error');
    store = MemoryLocalStore();
  }
  runMatruVaani(store);
}
