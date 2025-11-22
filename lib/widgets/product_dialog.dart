
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rice_shop_pos/models/product.dart';
import 'package:rice_shop_pos/providers/shop_provider.dart';

class ProductDialog extends StatefulWidget {
  final Product? product;
  const ProductDialog({super.key, this.product});

  @override
  State<ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<ProductDialog> {
  final _formKey = GlobalKey<FormState>();
  late String name, category;
  late double buy, sell;
  late int stock;

  @override
  void initState() {
    super.initState();
    name = widget.product?.name ?? '';
    category = widget.product?.category ?? 'Paw San';
    buy = widget.product?.buyingPrice ?? 0.0;
    sell = widget.product?.sellingPrice ?? 0.0;
    stock = widget.product?.stock ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.product == null ? "ပစ္စည်း ထည့်ရန်" : "ပစ္စည်း ပြင်ဆင်ရန်"),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: name,
                decoration: const InputDecoration(labelText: "ထုတ်ကုန်အမည်"),
                onSaved: (v) => name = v!,
                validator: (v) => v!.isEmpty ? 'လိုအပ်သည်' : null,
              ),
              TextFormField(
                initialValue: category,
                decoration: const InputDecoration(labelText: "အမျိုးအစား"),
                onSaved: (v) => category = v!,
              ),
              Row(
                children: [
                  Expanded(child: TextFormField(
                    initialValue: buy.toString(),
                    decoration: const InputDecoration(labelText: "ဝယ်ဈေး"),
                    keyboardType: TextInputType.number,
                    onSaved: (v) => buy = double.parse(v!),
                  )),
                  const SizedBox(width: 10),
                  Expanded(child: TextFormField(
                    initialValue: sell.toString(),
                    decoration: const InputDecoration(labelText: "ရောင်းဈေး"),
                    keyboardType: TextInputType.number,
                    onSaved: (v) => sell = double.parse(v!),
                  )),
                ],
              ),
              if(widget.product == null) // Only show stock field when creating new
                TextFormField(
                  initialValue: stock.toString(),
                  decoration: const InputDecoration(labelText: "စတင် အရေအတွက်"),
                  keyboardType: TextInputType.number,
                  onSaved: (v) => stock = int.parse(v!),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("မလုပ်ဆောင်ပါ")),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              _formKey.currentState!.save();
              final provider = Provider.of<ShopProvider>(context, listen: false);
              
              if (widget.product == null) {
                provider.addProduct(Product(
                  name: name, 
                  category: category, 
                  buyingPrice: buy, 
                  sellingPrice: sell, 
                  stock: stock
                ));
              } else {
                provider.updateProduct(Product(
                  id: widget.product!.id,
                  name: name, 
                  category: category, 
                  buyingPrice: buy, 
                  sellingPrice: sell, 
                  stock: widget.product!.stock // Keep existing stock, manage via Stock In
                ));
              }
              Navigator.pop(context);
            }
          },
          child: const Text("သိမ်းမည်"),
        )
      ],
    );
  }
}
