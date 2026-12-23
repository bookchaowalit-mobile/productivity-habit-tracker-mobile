// Renders the real screens with sample data at store sizes.
// Run: flutter test tool/store_screenshots.dart
// Output: build/store-screenshots/<ios-6.9|play-phone>/<name>.png
// This tool runs under flutter test, so the test-only API is safe here.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:habit_tracker/main.dart';
import 'package:habit_tracker/models/habit.dart';
import 'package:habit_tracker/services/storage_service.dart';

const sizes = {
  'ios-6.9': (Size(1320, 2868), 3.0),
  'play-phone': (Size(1080, 1920), 2.625),
};

Future<void> loadFonts() async {
  final dir =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(File('$dir/$name').readAsBytesSync());
  final roboto = FontLoader('Roboto')
    ..addFont(read('Roboto-Regular.ttf'))
    ..addFont(read('Roboto-Medium.ttf'))
    ..addFont(read('Roboto-Bold.ttf'));
  final icons = FontLoader('MaterialIcons')
    ..addFont(read('MaterialIcons-Regular.otf'));
  await roboto.load();
  await icons.load();
}

final _shot = GlobalKey();

Future<void> save(WidgetTester tester, String folder, String name) async {
  await tester.pumpAndSettle();
  final boundary =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image =
        await boundary.toImage(pixelRatio: tester.view.devicePixelRatio);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/store-screenshots/$folder/$name.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(png!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUpAll(loadFonts);

  for (final MapEntry(key: folder, value: (size, ratio)) in sizes.entries) {
    testWidgets('store screenshots $folder', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = ratio;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final now = DateTime.now();
      Set<String> last(int days, {bool today = true}) => {
            for (var i = today ? 0 : 1; i < days; i++)
              Habit.dateKey(DateTime(now.year, now.month, now.day - i)),
          };
      const daily = {1, 2, 3, 4, 5, 6, 7};
      await StorageService.saveHabits([
        Habit(id: '1', name: 'Read ten pages', schedule: daily, completions: last(12)),
        Habit(id: '2', name: 'Morning walk', schedule: daily, completions: last(5)),
        Habit(id: '3', name: 'Drink water', schedule: daily, completions: last(21)),
        Habit(id: '4', name: 'Practise Spanish', schedule: daily, completions: last(8, today: false)),
        Habit(id: '5', name: 'Plan tomorrow', schedule: daily, completions: last(3, today: false)),
      ]);
      await tester.pumpWidget(
          RepaintBoundary(key: _shot, child: const HabitTrackerApp()));
      await save(tester, folder, '1-today');
      await tester.tap(find.text('All habits'));
      await save(tester, folder, '2-all-habits');
      await tester.tap(find.text('Stats'));
      await save(tester, folder, '3-stats');
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
