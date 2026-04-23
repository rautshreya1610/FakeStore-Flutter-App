import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fakestore/models/Product.dart';

class ProductView extends StatefulWidget {
  const ProductView({super.key});

  @override
  State<ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<ProductView> {

  List<Product> productsList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  // 📥 FETCH PRODUCTS
  Future<void> fetchProducts() async {
    final response = await http.get(
      Uri.parse('https://fakestoreapi.com/products'),
    );

    if (response.statusCode == 200) {
      setState(() {
        productsList = productFromMap(response.body);
        isLoading = false;
      });
    }
  }

  // ➕ ADD PRODUCT
  Future<void> addProduct(String title, String price) async {
    final response = await http.post(
      Uri.parse('https://fakestoreapi.com/products'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "title": title,
        "price": double.parse(price),
        "description": "Demo",
        "category": "electronics"
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      setState(() {
        productsList.insert(0, Product(
          id: productsList.length + 1,
          title: title,
          price: double.parse(price),
          description: "Demo",
          category: "electronics",
          image: "https://i.pravatar.cc",
          rating: Rating(rate: 0, count: 0),
        ));
      });
    }
  }

  void showAddProductDialog() {
    TextEditingController titleController = TextEditingController();
    TextEditingController priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Product"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: "Product Title",
                ),
              ),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Price",
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                String title = titleController.text;
                String price = priceController.text;

                if (title.isNotEmpty && price.isNotEmpty) {
                  addProduct(title, price);
                  Navigator.pop(context);
                }
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  // UPDATE PRODUCT
  void updateProductDialog(Product product) {
    TextEditingController controller =
    TextEditingController(text: product.title);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Product"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: "Enter new product name",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                String newTitle = controller.text;

                await http.put(
                  Uri.parse('https://fakestoreapi.com/products/${product.id}'),
                  headers: {"Content-Type": "application/json"},
                  body: jsonEncode({
                    "title": newTitle,
                  }),
                );

                setState(() {
                  product.title = newTitle;
                });

                Navigator.pop(context);
              },
              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  // 🗑 DELETE PRODUCT
  Future<void> deleteProduct(int id) async {
    await http.delete(
      Uri.parse('https://fakestoreapi.com/products/$id'),
    );

    setState(() {
      productsList.removeWhere((p) => p.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Product List"),
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: productsList.length,
        itemBuilder: (context, index) {

          var product = productsList[index];

          return Card(
            margin: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Image.network(product.image, height: 150),

                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    product.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text("\$${product.price}"),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => updateProductDialog(product),
                    ),

                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => deleteProduct(product.id),
                    ),
                  ],
                )
              ],
            ),
          );
        },
      ),

      // ➕ FLOATING BUTTON
      floatingActionButton: FloatingActionButton(
        onPressed: showAddProductDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}