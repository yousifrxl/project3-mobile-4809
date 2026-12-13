import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// The wood colours used in the whole app.
const Color walnut = Color(0xFF4E342E); // dark wood: app bar and titles
const Color oak = Color(0xFF8D6E63); // medium wood: prices and spinner
const Color birch = Color(0xFFEFE2CF); // light wood: page background
const Color maple = Color(0xFFFAF3E7); // very light wood: cards

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Products',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: walnut),
        scaffoldBackgroundColor: birch,
        appBarTheme: const AppBarTheme(
          backgroundColor: walnut,
          foregroundColor: maple,
          centerTitle: true,
        ),
      ),
      home: const Home(),
    );
  }
}

// The model: one Product is one item from the API.
class Product {
  final String title;
  final double price;
  final String thumbnail;

  const Product({
    required this.title,
    required this.price,
    required this.thumbnail,
  });

  // Builds a Product from one JSON map of the "products" list.
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      title: json['title'],
      // The price can arrive as an int (10) or a double (9.99).
      price: json['price'].toDouble(),
      thumbnail: json['thumbnail'],
    );
  }
}

// One GET request: http.get -> jsonDecode -> a list of Product.
Future<List<Product>> getProducts() async {
  var response = await http.get(Uri.parse('https://dummyjson.com/products'));
  var decodedData = jsonDecode(response.body);

  List<Product> products = [];
  // The answer starts with { and the list is under the "products" key.
  for (var item in decodedData['products']) {
    products.add(Product.fromJson(item));
  }
  return products;
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  // The list starts empty, so the spinner shows first.
  List<Product> products = [];

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  // Starts the download, then setState fills the list and rebuilds the page.
  void loadProducts() async {
    var data = await getProducts();
    // If the page was closed while waiting, do nothing.
    if (!mounted) return;
    setState(() {
      products = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: products.isEmpty
          // While the list is empty: a spinner in the middle of the screen.
          ? const SizedBox.expand(
              child: Center(
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: CircularProgressIndicator(
                    color: oak,
                    strokeWidth: 4,
                  ),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              // Every row has the same height, so scrolling is cheaper.
              itemExtent: 92,
              itemCount: products.length,
              itemBuilder: (context, index) {
                return ProductRow(product: products[index]);
              },
            ),
    );
  }
}

// One row of the list: the image, the title and the price.
class ProductRow extends StatelessWidget {
  final Product product;

  const ProductRow({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: maple,
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Center(
        child: ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              product.thumbnail,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              // Decode the picture small: less memory, smoother scrolling.
              cacheWidth: 168,
              // If a picture fails to load, show an icon instead of an error.
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.image_not_supported, color: oak);
              },
            ),
          ),
          title: Text(
            product.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: walnut,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            '\$${product.price}',
            style: const TextStyle(color: oak, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
