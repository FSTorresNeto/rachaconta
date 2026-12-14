import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rachaconta/features/split_bill/domain/bill_calculator.dart';
import 'package:rachaconta/features/split_bill/domain/models/bill_item.dart';
import 'package:rachaconta/features/split_bill/domain/models/person.dart';

void main() {
  const people = [
    Person(id: 'ana', name: 'Ana', color: Colors.teal),
    Person(id: 'bia', name: 'Bia', color: Colors.blue),
  ];

  test('splits items only among their consumers', () {
    final calculator = BillCalculator(
      people: people,
      items: [
        BillItem(
          id: 'pizza',
          name: 'Pizza',
          price: 60,
          sharedByIds: {'ana', 'bia'},
        ),
        BillItem(
          id: 'suco',
          name: 'Suco',
          price: 10,
          sharedByIds: {'ana'},
        ),
      ],
      includeServiceFee: false,
      serviceFeePercent: 10,
    );

    expect(calculator.breakdowns[0].subtotal, 40);
    expect(calculator.breakdowns[1].subtotal, 30);
    expect(calculator.grandTotal, 70);
  });

  test('distributes service fee in cents without losing the remainder', () {
    final calculator = BillCalculator(
      people: people,
      items: [
        BillItem(
          id: 'item',
          name: 'Item',
          price: 10.10,
          sharedByIds: {'ana', 'bia'},
        ),
      ],
      includeServiceFee: true,
      serviceFeePercent: 10,
    );

    expect(calculator.serviceFeeTotal, 1.01);
    expect(calculator.breakdowns.map((item) => item.serviceFee), [0.51, 0.50]);
    expect(
      calculator.breakdowns.fold(0.0, (sum, item) => sum + item.serviceFee),
      calculator.serviceFeeTotal,
    );
  });

  test('reports items with no payer', () {
    final calculator = BillCalculator(
      people: people,
      items: [
        BillItem(
          id: 'item',
          name: 'Item',
          price: 25,
          sharedByIds: {},
        ),
      ],
      includeServiceFee: false,
      serviceFeePercent: 10,
    );

    expect(calculator.unassignedTotal, 25);
  });
}
