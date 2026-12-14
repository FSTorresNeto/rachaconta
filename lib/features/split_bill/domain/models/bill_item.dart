class BillItem {
  BillItem({
    required this.id,
    required this.name,
    required this.price,
    required this.sharedByIds,
  });

  final String id;
  final String name;
  final double price;
  final Set<String> sharedByIds;
}
