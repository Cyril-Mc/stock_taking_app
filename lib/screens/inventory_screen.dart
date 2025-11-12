import 'package:flutter/material.dart';
import '../db_helper.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  _InventoryScreenState createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final String _selectedCategory = 'All';
  final List<String> _categories = ['All', 'Laptop', 'Phones', 'Desktop', 'Other'];
  String _searchQuery = '';

  void _showSearchDialog() {
    final searchCtrl = TextEditingController(text: _searchQuery);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Search Items'),
        content: TextField(
          controller: searchCtrl,
          autofocus: true,
          decoration: InputDecoration(hintText: 'Enter item name'),
          onSubmitted: (value) {
            setState(() {
              _searchQuery = value.trim();
            });
            Navigator.of(ctx).pop();
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _searchQuery = searchCtrl.text.trim();
              });
              Navigator.of(ctx).pop();
            },
            child: Text('Search'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel'),
          ),
        ],
      ),
    );
  }
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  void loadItems() async {
    final data = await DBHelper.getItems();
    setState(() {
      items = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredItems = items.where((item) {
      final matchesSearch = _searchQuery.isEmpty || item["name"].toString().toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == 'All' || (item["category"] ?? 'Other') == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("Inventory"),
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            tooltip: 'Search',
            onPressed: _showSearchDialog,
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: filteredItems.length,
        itemBuilder: (context, index) {
          final item = filteredItems[index];
          return Dismissible(
            key: Key(item["id"].toString()),
            background: Container(
              color: Colors.green,
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.only(left: 20),
              child: Icon(Icons.edit, color: Colors.white),
            ),
            secondaryBackground: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: EdgeInsets.only(right: 20),
              child: Icon(Icons.delete, color: Colors.white),
            ),
            confirmDismiss: (direction) async {
              if (direction == DismissDirection.endToStart) {
                // Swipe left to delete
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text('Delete Item'),
                    content: Text('Are you sure you want to delete this item?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text('Cancel')),
                      TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text('Delete')),
                    ],
                  ),
                );
                return confirm ?? false;
              } else if (direction == DismissDirection.startToEnd) {
                // Swipe right to edit quantity
                int? newQty = await showDialog<int>(
                  context: context,
                  builder: (ctx) {
                    final qtyCtrl = TextEditingController(text: item["quantity"].toString());
                    return AlertDialog(
                      title: Text('Edit Quantity'),
                      content: TextField(
                        controller: qtyCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: 'New Quantity'),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text('Cancel')),
                        TextButton(
                          onPressed: () {
                            int? qty = int.tryParse(qtyCtrl.text.trim());
                            if (qty != null) {
                              Navigator.of(ctx).pop(qty);
                            }
                          },
                          child: Text('Save'),
                        ),
                      ],
                    );
                  },
                );
                if (newQty != null) {
                  await DBHelper.updateItemQuantity(item["id"], newQty);
                  loadItems();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Quantity updated')),
                  );
                }
                return false;
              }
              return false;
            },
            onDismissed: (direction) async {
              if (direction == DismissDirection.endToStart) {
                await DBHelper.deleteItem(item["id"]);
                loadItems();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Item deleted')),
                );
              }
            },
            child: Card(
              margin: EdgeInsets.all(8),
              child: ListTile(
                title: Text(item["name"]),
                trailing: Text("Qty: ${item["quantity"]}", style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text('Item Details'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Name: ${item["name"]}'),
                          Text('Quantity: ${item["quantity"]}'),
                          if (item.containsKey("id")) Text('ID: ${item["id"]}'),
                          // Add more fields here if available
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: FloatingActionButton(
            onPressed: () async {
              await Navigator.pushNamed(context, '/additem');
              loadItems();
            },
            tooltip: 'Add Item',
            child: Icon(Icons.add),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
