import 'package:material_ui/material_ui.dart';

import '../model/product.dart';
import '../store/app_store.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    List<Product> allProduct = store.products;

    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            for (Product product in allProduct)
              ListTile(
                title: Text(product.name),
                subtitle: Text(
                  '${product.stock.quantity}/${product.stock.capacity} in stock',
                ),
                trailing: Text('\$${formatCents(product.priceInCents)}'),
              ),
          ],
        ),
      ),
    );
  }
}
