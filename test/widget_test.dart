import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:py_calculator/main.dart';

void main() {
  testWidgets('renders all 20 iPhone calculator buttons without top toolbar icons',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PyCalculatorApp());

    // Verify all 20 keypad buttons exist.
    final expectedKeys = <String>[
      'btn_backspace',
      'btn_ac',
      'btn_percent',
      'btn_divide',
      'btn_7',
      'btn_8',
      'btn_9',
      'btn_multiply',
      'btn_4',
      'btn_5',
      'btn_6',
      'btn_subtract',
      'btn_1',
      'btn_2',
      'btn_3',
      'btn_add',
      'btn_sign',
      'btn_0',
      'btn_decimal',
      'btn_equals',
    ];
    for (final key in expectedKeys) {
      expect(find.byKey(Key(key)), findsOneWidget);
    }

    // Verify top-left history clock icon and scientific buttons are absent.
    expect(find.byIcon(CupertinoIcons.clock), findsNothing);
    expect(find.byIcon(CupertinoIcons.time), findsNothing);
    expect(find.text('sin'), findsNothing);
    expect(find.text('cos'), findsNothing);
  });

  testWidgets('performs 38,670 ÷ 50,000 = 0.7734 end-to-end in UI',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PyCalculatorApp());

    for (final key in <String>[
      'btn_3',
      'btn_8',
      'btn_6',
      'btn_7',
      'btn_0',
      'btn_divide',
      'btn_5',
      'btn_0',
      'btn_0',
      'btn_0',
      'btn_0',
      'btn_equals',
    ]) {
      await tester.tap(find.byKey(Key(key)));
      await tester.pump();
    }

    final expressionText =
        tester.widget<Text>(find.byKey(const Key('expression_display')));
    final mainText = tester.widget<Text>(find.byKey(const Key('main_display')));

    expect(expressionText.data, '38,670\u00F750,000');
    expect(mainText.data, '0.7734');
  });
}
