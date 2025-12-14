class Tax {
  final String id;
  final String name;
  final double rate;

  Tax({required this.id, required this.name, required this.rate});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'rate': rate};
  }

  factory Tax.fromMap(Map<String, dynamic> map) {
    return Tax(id: map['id'], name: map['name'], rate: map['rate']);
  }
}
