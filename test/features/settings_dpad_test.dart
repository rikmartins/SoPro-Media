import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_app/features/settings/widgets/settings_tiles.dart';

void main() {
  testWidgets('o comando atravessa um grupo de opções e só o OK escolhe', (
    tester,
  ) async {
    var selected = 'a';
    final above = FocusNode();
    final below = FocusNode();
    addTearDown(above.dispose);
    addTearDown(below.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => ListView(
              children: [
                TextButton(
                  focusNode: above,
                  autofocus: true,
                  onPressed: () {},
                  child: const Text('Cima'),
                ),
                DpadRadioGroup<String>(
                  groupValue: selected,
                  onChanged: (value) => setState(() => selected = value!),
                  child: const Column(
                    children: [
                      RadioListTile(value: 'a', title: Text('A')),
                      RadioListTile(value: 'b', title: Text('B')),
                      RadioListTile(value: 'c', title: Text('C')),
                    ],
                  ),
                ),
                TextButton(
                  focusNode: below,
                  onPressed: () {},
                  child: const Text('Baixo'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    // A descer passa-se pelas três opções e sai-se por baixo.
    for (var i = 0; i < 4; i++) {
      await press(LogicalKeyboardKey.arrowDown);
    }
    expect(below.hasFocus, isTrue);
    expect(selected, 'a');

    // E o mesmo a subir.
    for (var i = 0; i < 4; i++) {
      await press(LogicalKeyboardKey.arrowUp);
    }
    expect(above.hasFocus, isTrue);
    expect(selected, 'a');

    // O botão central do comando escolhe a opção com foco.
    await press(LogicalKeyboardKey.arrowDown);
    await press(LogicalKeyboardKey.arrowDown);
    await press(LogicalKeyboardKey.select);
    expect(selected, 'b');
  });
}
