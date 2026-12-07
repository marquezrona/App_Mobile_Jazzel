class DemoSaleLine {
  const DemoSaleLine({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
  });

  final String productId;
  final String productName;
  final int unitPrice;
  final int quantity;

  int get total => unitPrice * quantity;

  Map<String, Object> toJson() => {
    'productId': productId,
    'productName': productName,
    'unitPrice': unitPrice,
    'quantity': quantity,
  };

  factory DemoSaleLine.fromJson(Map<String, dynamic> json) => DemoSaleLine(
    productId: json['productId'] as String,
    productName: json['productName'] as String,
    unitPrice: json['unitPrice'] as int,
    quantity: json['quantity'] as int,
  );
}

class DemoTransaction {
  DemoTransaction({
    required this.id,
    required this.createdAt,
    required this.paymentMethod,
    required List<DemoSaleLine> items,
    required this.subtotal,
    required this.extraCost,
    required this.total,
  }) : items = List.unmodifiable(items);

  final String id;
  final DateTime createdAt;
  final String paymentMethod;
  final List<DemoSaleLine> items;
  final int subtotal;
  final int extraCost;
  final int total;

  Map<String, Object> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'paymentMethod': paymentMethod,
    'items': items.map((item) => item.toJson()).toList(),
    'subtotal': subtotal,
    'extraCost': extraCost,
    'total': total,
  };

  factory DemoTransaction.fromJson(Map<String, dynamic> json) =>
      DemoTransaction(
        id: json['id'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        paymentMethod: json['paymentMethod'] as String,
        items: (json['items'] as List<dynamic>)
            .map(
              (item) =>
                  DemoSaleLine.fromJson(Map<String, dynamic>.from(item as Map)),
            )
            .toList(),
        subtotal: json['subtotal'] as int,
        extraCost: json['extraCost'] as int,
        total: json['total'] as int,
      );
}
