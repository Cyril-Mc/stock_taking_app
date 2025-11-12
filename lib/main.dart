import 'package:flutter/material.dart';

import 'package:stock_taking_app_2/db_helper.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(StockApp());
}

class StockApp extends StatelessWidget {
  const StockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stock Taking App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, fontFamily: "Roboto"),
      initialRoute: '/',
      routes: {
        '/': (context) => SplashScreen(),
        '/welcome': (context) => WelcomeScreen(),
        '/register': (context) => RegisterScreen(),
        '/dashboard': (context) => DashboardScreen(),
        '/additem': (context) => StockHomePage(),
        '/login': (context) => LoginScreen(),
      },
    );
  }
}

class StockHomePage extends StatefulWidget {
  const StockHomePage({super.key});

  @override
  _StockHomePageState createState() => _StockHomePageState();
}

class _StockHomePageState extends State<StockHomePage> {
  List<Map<String, dynamic>> stockItems = [];

  final TextEditingController nameController = TextEditingController();
  final TextEditingController qtyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    refreshItems();
  }

  void refreshItems() async {
    final data = await DBHelper.getItems();
    setState(() {
      stockItems = data;
    });
  }

  void addItem() async {
    String name = nameController.text.trim();
    int qty = int.tryParse(qtyController.text.trim()) ?? 0;
    if (name.isNotEmpty) {
      await DBHelper.insertItem(name, qty);
      refreshItems();
      nameController.clear();
      qtyController.clear();
    }
  }

  void deleteItem(int id) async {
    await DBHelper.deleteItem(id);
    refreshItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("📦 Stock Taking App")),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: "Item Name"),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(8.0),
            child: TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Quantity"),
            ),
          ),
          ElevatedButton(onPressed: addItem, child: Text("Add Item")),
          Expanded(
            child: ListView.builder(
              itemCount: stockItems.length,
              itemBuilder: (context, index) {
                final item = stockItems[index];
                return ListTile(
                  title: Text(item["name"]),
                  subtitle: Text("Qty: ${item["quantity"]}"),
                  trailing: IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () => deleteItem(item["id"]),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
