import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:musicly/main.dart';

class _FakeAudioCache extends AudioCache {
  @override
  Future<Uri> load(String fileName) async => Uri.file('/test-cache/$fileName');
}

void main() {
  const channel = MethodChannel('xyz.luan/audioplayers');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    AudioCache.instance = _FakeAudioCache();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  List<String> methods() => calls.map((call) => call.method).toList();

  Color? tileColour(WidgetTester tester, IconData icon) {
    final tile = tester.widget<Container>(find.ancestor(
        of: find.byIcon(icon),
        matching: find.byWidgetPredicate(
            (w) => w is Container && w.decoration is BoxDecoration)));
    return (tile.decoration! as BoxDecoration).color;
  }

  testWidgets('shows the four sounds and the master volume toggle',
      (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Musicly'), findsOneWidget);
    for (final icon in [
      Icons.fireplace,
      Icons.water_drop_sharp,
      Icons.thunderstorm,
      Icons.wind_power,
    ]) {
      expect(find.byIcon(icon), findsOneWidget);
    }
    expect(find.byType(Slider), findsNWidgets(4));
    expect(find.byIcon(Icons.volume_up), findsOneWidget);
  });

  testWidgets('tapping a sound plays it and tapping again pauses it',
      (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byIcon(Icons.thunderstorm));
    await tester.pump();
    expect(methods(), contains('resume'));
    expect(tileColour(tester, Icons.thunderstorm), Colors.red);

    calls.clear();
    await tester.tap(find.byIcon(Icons.thunderstorm));
    await tester.pump();
    expect(methods(), contains('pause'));
    expect(methods(), isNot(contains('resume')));
    expect(tileColour(tester, Icons.thunderstorm), Colors.white);
  });

  testWidgets('the master toggle mutes every sound', (tester) async {
    await tester.pumpWidget(const MyApp());
    calls.clear();

    await tester.tap(find.byIcon(Icons.volume_up));
    await tester.pump();

    expect(find.byIcon(Icons.volume_off), findsOneWidget);
    final volumes = calls.where((call) => call.method == 'setVolume');
    expect(volumes, hasLength(4));
    expect(volumes.map((call) => (call.arguments as Map)['volume']),
        everyElement(0.0));
  });

  testWidgets('a slider sets the volume of its sound', (tester) async {
    await tester.pumpWidget(const MyApp());

    tester.widget<Slider>(find.byType(Slider).first).onChanged!(30);
    await tester.pump();

    final volume = calls.lastWhere((call) => call.method == 'setVolume');
    expect((volume.arguments as Map)['volume'], 0.3);
  });
}
