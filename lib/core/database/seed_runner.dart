import 'package:hive_flutter/hive_flutter.dart';
import 'package:invigil_app/core/database/database_helper.dart';
import 'package:invigil_app/core/database/seed_data.dart';

Future<void> runSeedIfNeeded(
  DatabaseHelper db,
  Box<dynamic> settingsBox,
) async {
  if (settingsBox.get('seeded') == true) return;
  await SeedData.insertAll(db);
  await settingsBox.put('seeded', true);
}
