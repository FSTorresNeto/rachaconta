import 'package:flutter/material.dart';

import '../domain/models/bill_item.dart';
import '../domain/models/person.dart';

class SampleBill {
  const SampleBill._({required this.people, required this.items});

  final List<Person> people;
  final List<BillItem> items;

  static const avatarColors = [
    Color(0xFF0D9488),
    Color(0xFF2563EB),
    Color(0xFF7C3AED),
    Color(0xFFDB2777),
    Color(0xFFEA580C),
    Color(0xFF16A34A),
    Color(0xFF0284C7),
    Color(0xFF9333EA),
    Color(0xFFE11D48),
    Color(0xFFD97706),
  ];

  factory SampleBill.create() {
    const names = [
      'Ana',
      'Bruno',
      'Carla',
      'Diego',
      'Elena',
      'Fábio',
      'Gabi',
      'Hugo',
      'Iris',
      'João',
    ];
    final people = List.generate(
      names.length,
      (index) => Person(
        id: 'p$index',
        name: names[index],
        color: avatarColors[index % avatarColors.length],
      ),
    );

    return SampleBill._(
      people: people,
      items: [
        BillItem(
          id: 'i1',
          name: 'Pizza Grande (Meio a Meio)',
          price: 90,
          sharedByIds: {'p0', 'p1', 'p2', 'p3', 'p4'},
        ),
        BillItem(
          id: 'i2',
          name: 'Jarra de Suco de Laranja',
          price: 24,
          sharedByIds: {'p5', 'p6'},
        ),
        BillItem(
          id: 'i3',
          name: 'Porção de Batata Frita',
          price: 45,
          sharedByIds: people.map((person) => person.id).toSet(),
        ),
        BillItem(
          id: 'i4',
          name: 'Refrigerantes (3 latas)',
          price: 21,
          sharedByIds: {'p7', 'p8', 'p9'},
        ),
      ],
    );
  }
}
