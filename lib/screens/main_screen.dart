import 'package:flutter/material.dart';
import 'package:provider/provider.dart' as provider;
import 'package:intl/intl.dart';
import 'package:rice_shop_pos/widgets/add_stock_dialog.dart';
import 'package:rice_shop_pos/widgets/product_dialog.dart';
import '../providers/shop_provider.dart';
import '../models/product.dart';
import 'package:rice_shop_pos/screens/login_screen.dart';
import 'package:rice_shop_pos/services/database_service.dart';

// Transaction detail list widget for reports



class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = [
    DashboardTab(),
    InventoryTab(),
    SalesTab(),
    ReportsTab(),
   
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("အန်တီမိုး"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => provider.Provider.of<ShopProvider>(context, listen: false).loadData(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
          )
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.teal,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'အကျဉ်းချုံး'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'ပစ္စည်းသစ်'),
          BottomNavigationBarItem(icon: Icon(Icons.point_of_sale), label: 'ရောင်း'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'အစီရင်ခံ'),
        ],
      ),
    );
  }
}

// --- 1. Dashboard Tab ---
class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final shopProvider = provider.Provider.of<ShopProvider>(context);
    // formatter removed (unused)

    final today = DateTime.now();

    String fmt(double v) => NumberFormat('#,##0.00', 'en_US').format(v);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("ဒီနေ့ ရောင်းရ", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          // Today (cached)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Sales', style: TextStyle(fontWeight: FontWeight.w600)),
                      Text('${fmt(shopProvider.todaySales)} Ks'),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Profit', style: TextStyle(fontWeight: FontWeight.w600)),
                      Text('${fmt(shopProvider.todayProfit)} Ks'),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // This Month
          FutureBuilder<Map<String, double>>(
            future: shopProvider.totalsForMonth(today),
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: LinearProgressIndicator(),
                );
              }
              final totals = snap.data ?? {'revenue': 0.0, 'profit': 0.0, 'cost': 0.0};
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('This Month', style: TextStyle(fontWeight: FontWeight.w600)),
                          Text('Sales: ${fmt(totals['revenue'] ?? 0.0)} Ks'),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Profit', style: TextStyle(fontWeight: FontWeight.w600)),
                          Text('${fmt(totals['profit'] ?? 0.0)} Ks'),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          // This Year
          FutureBuilder<Map<String, double>>(
            future: shopProvider.totalsForYear(today),
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: LinearProgressIndicator(),
                );
              }
              final totals = snap.data ?? {'revenue': 0.0, 'profit': 0.0, 'cost': 0.0};
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('This Year', style: TextStyle(fontWeight: FontWeight.w600)),
                          Text('Sales: ${fmt(totals['revenue'] ?? 0.0)} Ks'),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Profit', style: TextStyle(fontWeight: FontWeight.w600)),
                          Text('${fmt(totals['profit'] ?? 0.0)} Ks'),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 20),
          _StatCard(
            title: "ပစ္စည်းနည်း သတိပေး",
            value: "${shopProvider.lowStockCount} မျိုး",
            color: Colors.orange,
            icon: Icons.warning_amber,
          ),

          const SizedBox(height: 24),
          const Text("လျှင်မြန် လုပ်ဆောင်ချက်များ", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _ActionButton(icon: Icons.add_box, label: "ပစ္စည်းအသစ်", onTap: () {
                // Navigate to inventory logic via dialog
                showDialog(context: context, builder: (_) => const AddStockDialog());
              }),
              _ActionButton(icon: Icons.shopping_cart, label: "အရောင်းအသစ်", onTap: () {
                // Switch tab handled by parent, but here we can show instructions or dialog
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("ရောင်းပိုင်ခန်းသို့ သွားပါ")));
              }),
            ],
          )
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title, value;
  final Color color;
  final IconData icon;
  const _StatCard({required this.title, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Icon(icon, color: Colors.white), const SizedBox(width: 8), Text(title, style: const TextStyle(color: Colors.white70))]),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(radius: 30, backgroundColor: Colors.teal.shade100, child: Icon(icon, color: Colors.teal, size: 30)),
          const SizedBox(height: 8),
          Text(label)
        ],
      ),
    );
  }
}

// 4 sale--//

class SalesTab extends StatefulWidget {
  const SalesTab({super.key});

  @override
  State<SalesTab> createState() => _SalesTabState();
}

class _SalesTabState extends State<SalesTab> {
  Product? _selectedProduct;
  final _qtyController = TextEditingController(text: '1');
  final _customerController = TextEditingController();
  final _discountController = TextEditingController(text: '0');
  String _paymentType = 'cash';
  final _paidController = TextEditingController(text: '0');
  final _formKey = GlobalKey<FormState>(); // Form စစ်ဆေးဖို့ Key ထည့်ထားပါတယ်

  @override
  Widget build(BuildContext context) {
    final shopProvider = provider.Provider.of<ShopProvider>(context);
    final formatter = NumberFormat('#,##0', 'en_US');

    // ရွေးထားတဲ့ ပစ္စည်း (Selected Product) က စာရင်းထဲမှာ ရှိမရှိ ပြန်စစ်တာပါ
    if (_selectedProduct != null && !shopProvider.products.contains(_selectedProduct)) {
      _selectedProduct = null;
    }

    double total = 0;
    int qty = int.tryParse(_qtyController.text) ?? 0;

    if (_selectedProduct != null && qty > 0) {
      total = _selectedProduct!.sellingPrice * qty;
    }

    return SingleChildScrollView( // Keyboard ပေါ်ရင် Scroll လုပ်လို့ရအောင်ပါ
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("New Sale (အရောင်းစာရင်းသွင်းရန်)", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // Product Dropdown
            DropdownButtonFormField<Product>(
                decoration: const InputDecoration(
                  labelText: "ပစ္စည်းရွေးပါ (Select product)",
                  border: OutlineInputBorder()
                ),
              value: _selectedProduct,
              items: shopProvider.products.map((p) {
                return DropdownMenuItem(
                  value: p,
                  child: Text("${p.name} (${p.stock} bags)"),
                );
              }).toList(),
              onChanged: (val) {
                setState(() {
                  _selectedProduct = val;
                });
              },
              // ပစ္စည်းမရွေးရသေးရင် Error ပြပါမယ်
              validator: (value) => value == null ? 'ပစ္စည်းကို ရွေးပါ' : null,
            ),

            const SizedBox(height: 16),

            // ဝယ်သူနာမည် (Customer name)
            TextFormField(
              controller: _customerController,
              decoration: const InputDecoration(
                  labelText: "ဝယ်သူနာမည် (Customer name)",
                  border: OutlineInputBorder()
              ),
            ),

            const SizedBox(height: 12),

            // Discount Percent
            TextFormField(
              controller: _discountController,
              decoration: const InputDecoration(
                  labelText: "Discount (%)",
                  border: OutlineInputBorder()
              ),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState((){}),
              validator: (value) {
                if (value == null || value.isEmpty) return null; // optional
                final d = double.tryParse(value);
                if (d == null || d < 0 || d > 100) return '0-100 အတွင်းဖြစ်ရမည်';
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Payment Type
            DropdownButtonFormField<String>(
              value: _paymentType,
              decoration: const InputDecoration(labelText: 'Payment Type', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'cash', child: Text('Cash (လက်ငင်း)')),
                DropdownMenuItem(value: 'credit', child: Text('Credit / Debt (အကြွေး)')),
              ],
              onChanged: (v) => setState(() { _paymentType = v ?? 'cash'; }),
            ),

            const SizedBox(height: 12),

            // Paid Amount (only for credit; for cash we auto-fill)
            TextFormField(
              controller: _paidController,
              decoration: const InputDecoration(
                labelText: 'Amount Paid (ပေးဆောင်ငွေ)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              enabled: _paymentType == 'credit',
              validator: (v) {
                if (_paymentType == 'credit') {
                  if (v == null || v.isEmpty) return 'Enter amount paid';
                  final a = double.tryParse(v);
                  if (a == null || a < 0) return 'Invalid amount';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // အရေအတွက် (Quantity)
            TextFormField(
              controller: _qtyController,
              decoration: const InputDecoration(
                  labelText: "အရေအတွက် (Quantity)",
                  border: OutlineInputBorder()
              ),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState((){}), // ဈေးနှုန်းကို ချက်ချင်းတွက်ဖို့ပါ
              validator: (value) {
                if (value == null || value.isEmpty) return 'လိုအပ်ပါသည်';
                if (int.tryParse(value) == null || int.parse(value) <= 0) return 'အရေအတွက်မှားနေသည်';
                return null;
              },
            ),

            const SizedBox(height: 24),

            // Total Amount Display
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.teal.shade200)
              ),
              child: Column(
                children: [
                  const Text("Total Amount (စုစုပေါင်းကျသင့်ငွေ)", style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(
                      "${formatter.format(total)} Ks",
                      style: const TextStyle(fontSize: 32, color: Colors.teal, fontWeight: FontWeight.bold)
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Confirm Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(vertical: 16),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                // ၁။ အချက်အလက် ပြည့်စုံမှု ရှိမရှိ စစ်ပါတယ်
                if (!_formKey.currentState!.validate()) {
                  return;
                }

                // ၂။ ပစ္စည်းရွေးထားခြင်း ရှိမရှိ ထပ်စစ်ပါတယ်
                if (_selectedProduct == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select a product")));
                  return;
                }

                // ၃။ အရေအတွက်ယူပါတယ်
                final qty = int.tryParse(_qtyController.text) ?? 0;
                final customerName = _customerController.text.trim();
                final discountPercent = double.tryParse(_discountController.text) ?? 0.0;

                // ၄။ အရောင်းစာရင်းသွင်းပါတယ် (customer၊ discount နှင့် payment info)
                double paid = 0.0;
                if (_paymentType == 'credit') {
                  paid = double.tryParse(_paidController.text) ?? 0.0;
                }

                final error = await shopProvider.processSale(
                  _selectedProduct!.id!,
                  qty,
                  customerName: customerName,
                  discountPercent: discountPercent,
                  paymentType: _paymentType,
                  amountReceived: paid,
                );

                if (context.mounted) {
                  if (error != null) {
                    // Stock မလောက်ရင် Dialog နဲ့ ပြပါမယ်
                    showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text("ရောင်းမရပါ"),
                          content: Text(error), // "Not enough stock" စသဖြင့်ပြမယ်
                          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK"))],
                        )
                    );
                  } else {
                    // အောင်မြင်ရင် AlertDialog အဖြစ် ပြရန် (discount နဲ့ customer ဖော်ပြပါ)
                    final price = _selectedProduct!.sellingPrice * qty;
                    final dp = (discountPercent.clamp(0.0, 100.0) / 100.0);
                    final discounted = price * (1 - dp);
                    await showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text("ရောင်းပြီးပါပြီ ✅"),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("ပစ္စည်း: ${_selectedProduct!.name}"),
                            Text("ဝယ်သူ: ${customerName.isEmpty ? 'အမည်မရှိ' : customerName}"),
                            Text("အရေအတွက်: $qty အိတ်"),
                            const SizedBox(height: 8),
                            Text("Discount: ${discountPercent.toStringAsFixed(1)}%"),
                            const SizedBox(height: 6),
                            Text("စုစုပေါင်းကျသင့်: ${formatter.format(price)} Ks", style: const TextStyle(color: Colors.grey)),
                            Text("Discount-နောက်ထွက်: ${formatter.format(discounted)} Ks", style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('အိုကေ'),
                          ),
                        ],
                      ),
                    );

                    // Dialog ပိတ်ပြီးနောက် Form ကို ပြန်ရှင်းပါမယ်
                    if (!mounted) return;
                    setState(() {
                      _selectedProduct = null;
                      _qtyController.text = '1';
                      _customerController.text = '';
                      _discountController.text = '0';
                    });
                  }
                }
              },
              child: const Text("အရောင်း အတည်ပြုရန်", style: TextStyle(fontSize: 18)),
            )
          ],
        ),
      ),
    );
  }
}


 //--3 report --//
 
class ReportsTab extends StatelessWidget {
  const ReportsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final shopProvider = provider.Provider.of<ShopProvider>(context);
    final currencyFormatter = NumberFormat('#,##0', 'en_US');

    final today = DateTime.now();
    final monthStart = DateTime(today.year, today.month, 1);
    final nextMonth = DateTime(today.year, today.month + 1, 1);
    final monthEnd = nextMonth.subtract(const Duration(milliseconds: 1));
    final yearStart = DateTime(today.year, 1, 1);
    final nextYear = DateTime(today.year + 1, 1, 1);
    final yearEnd = nextYear.subtract(const Duration(milliseconds: 1));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Reports', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () => _showTransactionsForPeriod(context, shopProvider, currencyFormatter,
                  DateTime(today.year, today.month, today.day, 0, 0, 0),
                  DateTime(today.year, today.month, today.day, 23, 59, 59, 999),
                  'ယနေ့အရောင်းစာရင်း',
                ),
                child: const Text('ယနေ့'),
              ),
              ElevatedButton(
                onPressed: () => _showTransactionsForPeriod(context, shopProvider, currencyFormatter,
                  monthStart,
                  monthEnd,
                  'ဒီလအရောင်းစာရင်း',
                ),
                child: const Text('ဒီလ'),
              ),
              ElevatedButton(
                onPressed: () => _showTransactionsForPeriod(context, shopProvider, currencyFormatter,
                  yearStart,
                  yearEnd,
                  'ယခုနှစ်အရောင်းစာရင်း',
                ),
                child: const Text('နှစ်'),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _showTransactionsForPeriod(BuildContext context, ShopProvider shopProvider, NumberFormat currencyFormatter,
    DateTime start, DateTime end, String title) async {
    final txs = await shopProvider.transactionsBetween(start, end);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              txs.isEmpty
                ? const Text('No transactions found.')
                : SizedBox(
                    height: 400,
                    child: ListView.builder(
                      itemCount: txs.length,
                      itemBuilder: (ctx, i) {
                        final t = txs[i];
                        final product = shopProvider.products.firstWhere(
                          (p) => p.id == t.productId,
                          orElse: () => Product(
                            id: t.productId,
                            name: t.productName,
                            category: '',
                            buyingPrice: 0,
                            sellingPrice: 0,
                            stock: 0,
                          ),
                        );
                        String timeString = "";
                        try {
                          final dateTime = DateTime.parse(t.date);
                          timeString = DateFormat('yyyy-MM-dd h:mm a').format(dateTime);
                        } catch (e) {
                          timeString = t.date;
                        }
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            title: Text('${t.customerName.isEmpty ? "အမည်မရှိ" : t.customerName} (${t.paymentType})'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('ပစ္စည်း: ${product.name}'),
                                Text('အမျိုးအစား: ${product.category}'),
                                Text('အရေအတွက်: ${t.quantity}'),
                                Text('အချိန်: $timeString'),
                                Text('စုစုပေါင်း: ${currencyFormatter.format(t.totalRevenue)} Ks'),
                                if (t.balance > 0)
                                  Text('အကြွေး: ${currencyFormatter.format(t.balance)} Ks', style: const TextStyle(color: Colors.red)),
                              ],
                            ),
                            trailing: t.paymentType == 'credit' && t.balance > 0
                              ? IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.orange),
                                  tooltip: 'Mark as Paid',
                                  onPressed: () async {
                                    try {
                                      final updatedTx = t.toMap();
                                      updatedTx['amountReceived'] = t.totalRevenue;
                                      updatedTx['balance'] = 0;
                                      final db = await DatabaseService.instance.database;
                                      await db.update(
                                        'transactions',
                                        updatedTx,
                                        where: 'id = ?',
                                        whereArgs: [t.id],
                                      );
                                      Navigator.of(ctx).pop();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('အကြွေးပြန်ပေးပြီးပါပြီ')),
                                      );
                                      await shopProvider.loadData();
                                    } catch (e) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Error: ${e.toString()}')),
                                      );
                                    }
                                  },
                                )
                              : null,
                          ),
                        );
                      },
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}

// --- 2. Inventory Tab ---
class InventoryTab extends StatelessWidget {
  const InventoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final shopProvider = provider.Provider.of<ShopProvider>(context, listen: false);

    return Scaffold(
      body: ListView.builder(
        itemCount: shopProvider.products.length,
        itemBuilder: (ctx, i) {
          final p = shopProvider.products[i];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: p.stock < 5 ? Colors.red[100] : Colors.green[100],
                child: Text(p.name[0]),
              ),
              title: Text(p.name),
              subtitle: Text("${p.category} | ဝယ်: ${p.buyingPrice} | ရောင်း: ${p.sellingPrice}"),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("${p.stock} အိတ်", style: const TextStyle(fontWeight: FontWeight.bold)),
                  if(p.stock < 5) const Text("ပစ္စည်းနည်းနေပါသည်", style: TextStyle(color: Colors.red, fontSize: 10)),
                ],
              ),
              onTap: () => showDialog(context: context, builder: (_) => ProductDialog(product: p)),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showDialog(context: context, builder: (_) => const ProductDialog()),
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

