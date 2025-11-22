
class SaleTransaction {
  final int? id;
  final int productId;
  final String productName;
  final int quantity;
  final double totalCost; // quantity * buyingPrice
  final double totalRevenue; // quantity * sellingPrice (after discount)
  final double profit; // revenue - cost
  final double discount; // percent (0-100)
  final String customerName;
  final String paymentType; // 'cash' or 'credit'
  final double amountReceived; // amount actually paid by customer
  final double balance; // remaining due (if credit)
  final String date; // ISO 8601 string

  SaleTransaction({
    this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.totalCost,
    required this.totalRevenue,
    required this.profit,
    required this.discount,
    required this.customerName,
    required this.paymentType,
    required this.amountReceived,
    required this.balance,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'totalCost': totalCost,
      'totalRevenue': totalRevenue,
      'profit': profit,
      'discount': discount,
      'customerName': customerName,
      'paymentType': paymentType,
      'amountReceived': amountReceived,
      'balance': balance,
      'date': date,
    };
  }

  factory SaleTransaction.fromMap(Map<String, dynamic> map) {
    return SaleTransaction(
      id: map['id'],
      productId: map['productId'],
      productName: map['productName'],
      quantity: map['quantity'],
      totalCost: map['totalCost'],
      totalRevenue: map['totalRevenue'],
      profit: map['profit'],
      discount: (map['discount'] ?? 0).toDouble(),
      customerName: map['customerName'] ?? '',
      paymentType: map['paymentType'] ?? 'cash',
      amountReceived: (map['amountReceived'] ?? 0).toDouble(),
      balance: (map['balance'] ?? 0).toDouble(),
      date: map['date'],
    );
  }
}
