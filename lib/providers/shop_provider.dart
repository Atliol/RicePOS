import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/product.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';

class ShopProvider with ChangeNotifier {
  List<Product> _products = [];
  List<SaleTransaction> _todayTransactions = [];
  bool _isLoading = false;

  List<Product> get products => _products;
  List<SaleTransaction> get todayTransactions => _todayTransactions;
  bool get isLoading => _isLoading;

  // Dashboard Stats
  double get todaySales => _todayTransactions.fold(0, (sum, item) => sum + item.totalRevenue);
  double get todayProfit => _todayTransactions.fold(0, (sum, item) => sum + item.profit);
  int get lowStockCount => _products.where((p) => p.stock < 5).length;

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    _products = await DatabaseService.instance.readAllProducts();
    
    final now = DateTime.now();
    final dateStr = DateFormat('yyyy-MM-dd').format(now);
    _todayTransactions = await DatabaseService.instance.readTransactionsByDate(dateStr);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addProduct(Product product) async {
    await DatabaseService.instance.createProduct(product);
    await loadData();
  }

  Future<void> updateProduct(Product product) async {
    await DatabaseService.instance.updateProduct(product);
    await loadData();
  }

  Future<void> deleteProduct(int id) async {
    await DatabaseService.instance.deleteProduct(id);
    await loadData();
  }

  Future<void> addStock(int productId, int quantity) async {
    final product = _products.firstWhere((p) => p.id == productId);
    final updatedProduct = Product(
      id: product.id,
      name: product.name,
      category: product.category,
      buyingPrice: product.buyingPrice,
      sellingPrice: product.sellingPrice,
      stock: product.stock + quantity,
    );
    await updateProduct(updatedProduct);
  }

  // THE CORE LOGIC: STOCK OUT / SELL
  // processSale now accepts optional customerName and discountPercent (0-100)
  Future<String?> processSale(int productId, int quantity, {String customerName = '', double discountPercent = 0.0, String paymentType = 'cash', double amountReceived = 0.0}) async {
    final product = _products.firstWhere((p) => p.id == productId);

    if (product.stock < quantity) {
      return "Not enough stock! Available: ${product.stock}";
    }

    // 1. Calculate Financials
    double cost = product.buyingPrice * quantity;
    double revenue = product.sellingPrice * quantity;
    // apply discount percent
    final dp = discountPercent.clamp(0.0, 100.0) / 100.0;
    double discountedRevenue = revenue * (1 - dp);
    double profit = discountedRevenue - cost;

    // 2. Create Transaction Record
    // determine amountReceived and balance
    double finalAmountReceived = amountReceived;
    if (paymentType == 'cash') {
      finalAmountReceived = discountedRevenue;
    }
    final double balance = (discountedRevenue - finalAmountReceived).clamp(0.0, double.infinity);

    final transaction = SaleTransaction(
      productId: product.id!,
      productName: product.name,
      quantity: quantity,
      totalCost: cost,
      totalRevenue: discountedRevenue,
      profit: profit,
      discount: discountPercent,
      customerName: customerName,
      paymentType: paymentType,
      amountReceived: finalAmountReceived,
      balance: balance,
      date: DateTime.now().toIso8601String(),
    );

    await DatabaseService.instance.createTransaction(transaction);

    // 3. Update Stock
    final updatedProduct = Product(
      id: product.id,
      name: product.name,
      category: product.category,
      buyingPrice: product.buyingPrice,
      sellingPrice: product.sellingPrice,
      stock: product.stock - quantity,
    );
    
    await DatabaseService.instance.updateProduct(updatedProduct);
    
    await loadData(); // Refresh UI
    return null; // Success
  }

  // --- Period Aggregation Helpers ---
  Future<List<SaleTransaction>> transactionsBetween(DateTime start, DateTime end) async {
    final startIso = start.toIso8601String();
    final endIso = end.toIso8601String();
    return await DatabaseService.instance.readTransactionsBetween(startIso, endIso);
  }

  Future<Map<String, double>> totalsForPeriod(DateTime start, DateTime end) async {
    final txs = await transactionsBetween(start, end);
    double revenue = 0.0;
    double cost = 0.0;
    double profit = 0.0;
    for (final t in txs) {
      revenue += t.totalRevenue;
      cost += t.totalCost;
      profit += t.profit;
    }
    return {
      'revenue': revenue,
      'cost': cost,
      'profit': profit,
      'count': txs.length.toDouble(),
    };
  }

  Future<Map<String, double>> totalsForDay(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day, 0, 0, 0);
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
    return await totalsForPeriod(start, end);
  }

  Future<Map<String, double>> totalsForMonth(DateTime date) async {
    final start = DateTime(date.year, date.month, 1, 0, 0, 0);
    final nextMonth = DateTime(date.year, date.month + 1, 1);
    final end = nextMonth.subtract(const Duration(milliseconds: 1));
    return await totalsForPeriod(start, end);
  }

  Future<Map<String, double>> totalsForYear(DateTime date) async {
    final start = DateTime(date.year, 1, 1, 0, 0, 0);
    final nextYear = DateTime(date.year + 1, 1, 1);
    final end = nextYear.subtract(const Duration(milliseconds: 1));
    return await totalsForPeriod(start, end);
  }
}
