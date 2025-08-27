import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import '../utilities/urls.dart';
import '../models/product_model.dart';

class ProductList extends StatefulWidget {
  const ProductList({super.key});

  @override
  State<ProductList> createState() => _ProductListState();
}

class _ProductListState extends State<ProductList> {
  List<Product> _productList = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      Uri link = Uri.parse(url.getProduct);
      Response response = await get(link);

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(response.body);
        final productsJson = decodedData['data'] as List;

        _productList = productsJson.map((productJson) {
          Product product = Product();
          product.id = productJson['_id'];
          product.productName = productJson['ProductName'] ?? '';
          product.productCode = productJson['ProductCode'].toInt();
          product.quantity = productJson['Qty'].toInt();
          product.price = productJson['UnitPrice'].toInt();
          product.totalPrice = productJson['TotalPrice'].toInt();
          product.imageUrl = productJson['Img'] ?? '';
          return product;
        }).toList();
      }
    } catch (e) {
      print("Error fetching products: $e");
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product List')),
      body: Expanded(
        child: _productList.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : ListView.separated(
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: CircleAvatar(radius: 35),
                    title: Text(
                      _productList[index].productName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Row(
                      children: [
                        Text("Code: ${_productList[index].productCode}"),
                        const SizedBox(width: 20),
                        Text("Qty: ${_productList[index].quantity}"),
                        const SizedBox(width: 20),
                        Text("Price: ${_productList[index].price}"),
                      ],
                    ),
                  );
                },
                separatorBuilder: (context, index) =>
                    const Divider(indent: 100),
                itemCount: _productList.length,
              ),
      ),
    );
  }
}
