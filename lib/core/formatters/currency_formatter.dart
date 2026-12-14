String formatBrl(double value) {
  final fixed = value.toStringAsFixed(2);
  final parts = fixed.split('.');
  final integerPart = parts[0].replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]}.',
  );

  return 'R\$ $integerPart,${parts[1]}';
}
