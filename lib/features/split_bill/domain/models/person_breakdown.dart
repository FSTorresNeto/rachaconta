import 'person.dart';

typedef ItemShare = ({String itemName, double share, int splitCount});

class PersonBreakdown {
  const PersonBreakdown({
    required this.person,
    required this.items,
    required this.subtotal,
    required this.serviceFee,
  });

  final Person person;
  final List<ItemShare> items;
  final double subtotal;
  final double serviceFee;

  double get total => subtotal + serviceFee;
}
