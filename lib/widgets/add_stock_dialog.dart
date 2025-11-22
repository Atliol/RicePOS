
import 'package:flutter/material.dart';
import 'package:rice_shop_pos/models/product.dart';
import 'package:rice_shop_pos/providers/shop_provider.dart';
import 'package:provider/provider.dart';

class AddStockDialog extends StatefulWidget {
  const AddStockDialog({super.key});

  @override
  State<AddStockDialog> createState() => _AddStockDialogState();
}

class _AddStockDialogState extends State<AddStockDialog> {
  Product? _selectedProduct;
  String _qty = '0';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ShopProvider>(context, listen: false);

    return AlertDialog(
      title: const Text("ကုန်ပစ္စည်း ထည့်ရန်"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<Product>(
            isExpanded: true,
            hint: const Text("ပစ္စည်းရွေးပါ"),
            items: provider.products.map((p) => DropdownMenuItem(value: p, child: Text(p.name))).toList(),
            onChanged: (v) => setState(() => _selectedProduct = v),
          ),
          TextField(
            decoration: const InputDecoration(labelText: "ထည့်ရန် အရေအတွက်"),
            keyboardType: TextInputType.number,
            onChanged: (v) => _qty = v,
          )
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("မလုပ်ဆောင်ပါ")),
        ElevatedButton(
          onPressed: _selectedProduct == null ? null : () {
            final q = int.tryParse(_qty) ?? 0;
            if (q > 0) {
              provider.addStock(_selectedProduct!.id!, q);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("ကုန်ပစ္စည်းအကောင်းပြန်လည်ထည့်ပြီးပါပြီ")));
            }
          },
          child: const Text("ထည့်မည်"),
        )
      ],
    );
  }
}