import 'package:flutter/material.dart';
import 'inventory_screen.dart';
import 'package:fl_chart/fl_chart.dart';
import '../db_helper.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: DBHelper.getItems(),
      builder: (context, snapshot) {
        final items = snapshot.data ?? [];
        // Group by category and sum quantities
        final Map<String, int> categoryTotals = {};
        for (var item in items) {
          final cat = item['category'] ?? 'Other';
          final qty = (item['quantity'] ?? 0);
          categoryTotals[cat] = (categoryTotals[cat] ?? 0) + (qty is int ? qty : (qty as num).toInt());
        }
        final categories = categoryTotals.keys.toList();
        return Scaffold(
          appBar: AppBar(
            title: Text("Dashboard"),
            actions: [
              IconButton(
                icon: Icon(Icons.account_circle),
                tooltip: 'Profile',
                onPressed: () async {
                  showModalBottomSheet(
                    context: context,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    builder: (ctx) {
                      final user = DBHelper.currentUser;
                      final String userName = user != null ? user['name'] ?? '' : '';
                      final String userEmail = user != null ? user['email'] ?? '' : '';
                      return Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.account_circle, size: 40, color: Colors.blue),
                                SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(userName, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    Text(userEmail, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(height: 24),
                            Divider(),
                            ListTile(
                              leading: Icon(Icons.logout, color: Colors.red),
                              title: Text('Logout', style: TextStyle(color: Colors.red)),
                              onTap: () {
                                DBHelper.currentUser = null;
                                Navigator.pop(ctx);
                                Navigator.pushReplacementNamed(context, '/login');
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
          drawer: Drawer(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                DrawerHeader(
                  decoration: BoxDecoration(color: Colors.blue),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.account_circle, size: 64, color: Colors.white),
                      SizedBox(height: 8),
                      Text('Menu', style: TextStyle(color: Colors.white, fontSize: 20)),
                    ],
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.dashboard),
                  title: Text('Dashboard'),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.inventory),
                  title: Text('Inventory'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => InventoryScreen()),
                    );
                  },
                ),
                ListTile(
                  leading: Icon(Icons.add_box),
                  title: Text('Add Item'),
                  onTap: () {
                    Navigator.pushNamed(context, '/additem');
                  },
                ),
              ],
            ),
          ),
          body: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text("Total Items", style: TextStyle(color: Colors.grey)),
                          Text("${items.length}", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        ]),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text("Total Quantity", style: TextStyle(color: Colors.grey)),
                          Text("${items.fold<int>(0, (sum, item) => sum.toInt() + ((item['quantity'] ?? 0) as int? ?? ((item['quantity'] ?? 0) as num).toInt()))}", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        ]),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),
                Expanded(
                  child: BarChart(
                    BarChartData(
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (double value, TitleMeta meta) {
                              final idx = value.toInt();
                              if (idx >= 0 && idx < categories.length) {
                                return Text(categories[idx]);
                              }
                              return Text('');
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        for (int i = 0; i < categories.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(toY: categoryTotals[categories[i]]?.toDouble() ?? 0, color: Colors.blue),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => InventoryScreen()),
                    );
                  },
                  child: Text("Go to Inventory"),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
