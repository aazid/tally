class VoucherEntry {
  final String ledgerId;
  final double amount;
  final String? taxId;

  VoucherEntry({required this.ledgerId, required this.amount, this.taxId});
}
