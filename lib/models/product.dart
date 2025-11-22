class Product {
  final int? id;
  final String name;
  final String category;
  final double buyingPrice;
  final double sellingPrice;
  final int stock;

  Product({
    this.id,
    required this.name,
    required this.category,
    required this.buyingPrice,
    required this.sellingPrice,
    required this.stock,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'buyingPrice': buyingPrice,
      'sellingPrice': sellingPrice,
      'stock': stock,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      buyingPrice: map['buyingPrice'],
      sellingPrice: map['sellingPrice'],
      stock: map['stock'],
    );
  }

  // +++++ အောက်ပါ Code များကို ထပ်ထည့်ပေးပါ +++++

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}