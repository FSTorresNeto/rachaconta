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
    expect(find.text('Dividido para 10 de 10 pessoas • R\$ 3,00 / pessoa'),
        findsOneWidget);
  });

  testWidgets('service fee is split evenly across all attendees', (
    tester,
  ) async {
    await tester.pumpWidget(const RachaContaApp());

    await tester.tap(find.text('Resumo'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Consumo: R\$ 22,50 + 10%: R\$ 1,80'),
      findsAtLeastNWidgets(1),
    );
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
