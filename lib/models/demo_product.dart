class DemoProduct {
  const DemoProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.code,
    required this.category,
    required this.price,
    required this.stock,
  });

  final String id;
  final String name;
  final String description;
  final String code;
  final String category;
  final int price;
  final int stock;

  DemoProduct copyWith({int? stock}) => DemoProduct(
    id: id,
    name: name,
    description: description,
    code: code,
    category: category,
    price: price,
    stock: stock ?? this.stock,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'code': code,
    'category': category,
    'price': price,
    'stock': stock,
  };

  factory DemoProduct.fromJson(Map<String, dynamic> json) => DemoProduct(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String,
    code: json['code'] as String,
    category: json['category'] as String,
    price: json['price'] as int,
    stock: json['stock'] as int,
  );
}
