import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prototype/pages/call/incoming_call_page.dart';
import 'package:prototype/services/call_vibration.dart';
import 'scenario_test.dart' show FakeAudio;

void main() {
  testWidgets('수신 진동은 백그라운드와 응답에서 멈추고 통화 중에는 재개되지 않는다', (t) async {
    final events = <String>[];
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(CallVibration.channel, (call) async {
      events.add(call.method);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(CallVibration.channel, null),
    );
    final audio = FakeAudio();
    final nav = GlobalKey<NavigatorState>();
    await t.pumpWidget(MaterialApp(navigatorKey: nav, home: const Scaffold()));
    void enter() => nav.currentState!.push(
      MaterialPageRoute<bool>(
        builder: (_) => IncomingCallPage(createAudio: () => audio),
      ),
    );
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    enter();
    await t.pumpAndSettle();
    expect(events, ['start']);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await t.pump();
    expect(events, ['start', 'stop']);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    expect(events, ['start', 'stop', 'start']);
    await t.tap(find.text('응답'));
    await t.pumpAndSettle();
    expect(events.last, 'stop');
    expect(audio.plays, 1);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    audio.end.add(null);
    await t.pumpAndSettle();
    expect(events, ['start', 'stop', 'start', 'stop']);
    enter();
    await t.pumpAndSettle();
    nav.currentState!.pop();
    await t.pumpAndSettle();
    expect(events, ['start', 'stop', 'start', 'stop', 'start', 'stop']);
  });
}
