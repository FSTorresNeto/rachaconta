import 'models/bill_item.dart';
import 'models/person.dart';
import 'models/person_breakdown.dart';

class BillCalculator {
  const BillCalculator({
    required this.people,
    required this.items,
    required this.includeServiceFee,
    required this.serviceFeePercent,
  });

  final List<Person> people;
  final List<BillItem> items;
  final bool includeServiceFee;
  final double serviceFeePercent;

  double get subtotal => items.fold(0, (sum, item) => sum + item.price);

  double get unassignedTotal => items
      .where((item) => item.sharedByIds.isEmpty)
      .fold(0, (sum, item) => sum + item.price);

  double get serviceFeeTotal {
    if (!includeServiceFee) return 0;
    return (subtotal * serviceFeePercent).round() / 100;
  }

  double get grandTotal => subtotal + serviceFeeTotal;

  List<PersonBreakdown> get breakdowns {
    final feeInCents = (serviceFeeTotal * 100).round();
    final baseFeeInCents = people.isEmpty ? 0 : feeInCents ~/ people.length;
    final extraCents = people.isEmpty ? 0 : feeInCents % people.length;

    return people.asMap().entries.map((entry) {
      final person = entry.value;
      final itemShares = <ItemShare>[];
      var personSubtotal = 0.0;

      for (final item in items) {
        if (!item.sharedByIds.contains(person.id)) continue;

        final splitCount = item.sharedByIds.length;
        final share = item.price / splitCount;
        personSubtotal += share;
        itemShares.add((
          itemName: item.name,
          share: share,
          splitCount: splitCount,
        ));
      }

      final serviceFeeInCents =
          baseFeeInCents + (entry.key < extraCents ? 1 : 0);
      return PersonBreakdown(
        person: person,
        items: itemShares,
        subtotal: personSubtotal,
        serviceFee: serviceFeeInCents / 100,
      );
    }).toList(growable: false);
  }
}
