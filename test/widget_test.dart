import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rachaconta/app/app.dart';

void main() {
  testWidgets('a new item can be added to the bill', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const RachaContaApp());

    await tester.tap(find.text('Novo Item'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Brownie');
    await tester.enterText(fields.at(1), '30,00');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Salvar Item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar Item'));
    await tester.pumpAndSettle();

    expect(find.text('Brownie'), findsOneWidget);
    expect(
      find.text('⚠️ Ninguém selecionado para pagar este item!'),
      findsOneWidget,
    );
  });

  testWidgets('starts with an empty bill', (tester) async {
    await tester.pumpWidget(const RachaContaApp());

    expect(find.text('Itens (0)'), findsOneWidget);
    expect(find.text('Mesa (0)'), findsOneWidget);
    expect(find.text('R\$ 0,00'), findsWidgets);
  });

  testWidgets('an item without a price is not saved', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const RachaContaApp());

    await tester.tap(find.text('Novo Item'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Item sem valor');
    await tester.tap(find.text('Salvar Item'));
    await tester.pumpAndSettle();

    expect(find.text('Informe o valor do item.'), findsOneWidget);
    expect(find.text('Adicionar Item à Conta'), findsOneWidget);
  });
}
