import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:musicly/main.dart';
import 'package:musicly/models.dart';
import 'package:musicly/soundbox.dart';

class _FakeAudioCache extends AudioCache {
  @override
  Future<Uri> load(String fileName) async => Uri.file('/test-cache/$fileName');
}

void main() {
  const channel = MethodChannel('xyz.luan/audioplayers');
  final volumes = <String, double>{};
  final volumeAtResume = <String, double?>{};
  final releaseModes = <String, String>{};

  setUp(() {
    volumes.clear();
    volumeAtResume.clear();
    releaseModes.clear();
    AudioCache.instance = _FakeAudioCache();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      final args = call.arguments as Map;
      final playerId = args['playerId'] as String;
      switch (call.method) {
        case 'setVolume':
          volumes[playerId] = args['volume'] as double;
          break;
        case 'setReleaseMode':
          releaseModes[playerId] = args['releaseMode'] as String;
          break;
        case 'resume':
          volumeAtResume[playerId] = volumes[playerId];
          break;
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  Finder soundBox(DataType type) =>
      find.byWidgetPredicate((w) => w is SoundBox && w.data.type == type);

  String playerIdOf(WidgetTester tester, DataType type) =>
      tester.widget<SoundBox>(soundBox(type)).player.playerId;

  Future<void> moveSlider(
      WidgetTester tester, DataType type, double value) async {
    final slider = tester.widget<Slider>(
        find.descendant(of: soundBox(type), matching: find.byType(Slider)));
    slider.onChanged!(value);
    await tester.pump();
  }

  testWidgets('a started sound loops instead of stopping at the end',
      (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byIcon(Icons.fireplace));
    await tester.pump();

    expect(releaseModes[playerIdOf(tester, DataType.fire)], 'ReleaseMode.loop');
  });

  testWidgets('a sound starts at the level its slider shows', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byIcon(Icons.fireplace));
    await tester.pump();

    expect(volumeAtResume[playerIdOf(tester, DataType.fire)], 0.6);
  });

  testWidgets('turning the master volume back on restores each slider level',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await moveSlider(tester, DataType.fire, 30);

    await tester.tap(find.byIcon(Icons.volume_up));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.volume_off));
    await tester.pump();

    expect(volumes[playerIdOf(tester, DataType.fire)], 0.3);
    for (final type in [DataType.rain, DataType.thunder, DataType.wind]) {
      expect(volumes[playerIdOf(tester, type)], 0.6);
    }
  });

  testWidgets('moving a slider while muted keeps the sound silent',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.byIcon(Icons.volume_up));
    await tester.pump();

    await moveSlider(tester, DataType.fire, 30);
    expect(volumes[playerIdOf(tester, DataType.fire)], 0.0);

    await tester.tap(find.byIcon(Icons.volume_off));
    await tester.pump();
    expect(volumes[playerIdOf(tester, DataType.fire)], 0.3);
  });
}
