import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahand_consortium/src/heritage_page.dart';

void main() {
  testWidgets('Reader navigation and archive index', (tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    addTearDown(()=>messenger.setMockMessageHandler('flutter/assets',null));
    await tester.pumpWidget(const MaterialApp(home: PresidentPage()));
    await tester.pumpAndSettle();
    final handler = (ByteData? message) async {
      final name = utf8.decode(message!.buffer.asUint8List(message.offsetInBytes,message.lengthInBytes));
      if (name != 'assets/heritage/volumes.json') return null;
      return ByteData.sublistView(Uint8List.fromList(utf8.encode(jsonEncode({'president':[['First','One'],['Second','Two']]}))));
    };
    messenger.setMockMessageHandler('flutter/assets',handler);
    await tester.tap(find.text('زندگی‌نامه و سوابق'));
    await tester.pumpAndSettle();
    expect(find.text('One'), findsOneWidget);
    messenger.setMockMessageHandler('flutter/assets',null);
    await tester.tap(find.byTooltip('فهرست'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    expect(find.text('Two'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
