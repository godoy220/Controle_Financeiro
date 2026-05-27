import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

void configureDatabaseFactory() {
  sqflite.databaseFactory = databaseFactoryFfiWebNoWebWorker;
}

String resolveDatabaseName(String name) => 'file:$name';
