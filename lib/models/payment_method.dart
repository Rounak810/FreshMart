
class PaymentMethod {
  final int id;
  final String name;
  final String type;
  final String logo;
  final bool isActive;

  PaymentMethod({
    required this.id,
    required this.name,
    required this.type,
    required this.logo,
    required this.isActive,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      logo: json['logo'],
      isActive: json['isActive'],
    );
  }
}
