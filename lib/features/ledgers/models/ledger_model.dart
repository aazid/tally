class Ledger {
  final String id;
  final String name;
  final String type;
  final double openingBalance;

  Ledger({
    required this.id,
    required this.name,
    required this.type,
    required this.openingBalance,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'opening_balance': openingBalance,
    };
  }

  factory Ledger.fromMap(Map<String, dynamic> map) {
    return Ledger(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      openingBalance: map['opening_balance'],
    );
  }
}
