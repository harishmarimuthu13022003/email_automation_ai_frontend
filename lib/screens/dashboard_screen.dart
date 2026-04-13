import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/data_provider.dart';
import 'leads_screen.dart';
import 'invoices_screen.dart';
import 'email_activity_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      const AnalyticsView(),
      const InvoicesScreen(),
      const LeadsScreen(),
      const EmailActivityScreen(),
    ];

    return Scaffold(
      body: Row(
        children: [
          // 🚀 LEFT SIDEBAR (The React Look)
          Container(
            width: 260,
            color: const Color(0xFF1B1B29),
            padding: const EdgeInsets.symmetric(vertical: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(child: Text("A", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20))),
                      ),
                      const SizedBox(width: 12),
                      const Text("Email Automation", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                _buildNavItem(0, "Dashboard", Icons.grid_view_rounded),
                _buildNavItem(1, "Invoices", Icons.receipt_long_rounded),
                _buildNavItem(2, "Leads", Icons.people_alt_rounded),
                _buildNavItem(3, "Activity", Icons.mail_outline_rounded),
                const Spacer(),
                const Divider(color: Colors.white10),
              ],
            ),
          ),
          
          // 🖥️ MAIN CONTENT
          Expanded(
            child: Container(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Stack(
                children: [
                   _pages[_selectedIndex],
                   Positioned(
                     bottom: 30, right: 30,
                     child: FloatingActionButton.extended(
                        backgroundColor: Theme.of(context).primaryColor,
                        onPressed: () => Provider.of<DataProvider>(context, listen: false).triggerAgent(),
                        icon: const Icon(Icons.rocket_launch),
                        label: const Text("Run AI Agent"),
                     ),
                   )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, String label, IconData icon) {
    bool active = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: active ? Theme.of(context).primaryColor.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: active ? Border.all(color: Theme.of(context).primaryColor.withOpacity(0.3)) : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: active ? Theme.of(context).primaryColor : Colors.grey[400], size: 22),
            const SizedBox(width: 16),
            Text(label, style: TextStyle(
              color: active ? Colors.white : Colors.grey[400],
              fontWeight: active ? FontWeight.bold : FontWeight.w500,
            )),
          ],
        ),
      ),
    );
  }
}

class AnalyticsView extends StatelessWidget {
  const AnalyticsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<DataProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final stats = provider.analytics;

        return Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('System Overview', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
              const Text('Overview of your business performance.', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 40),
              
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Total Revenue', '\$${(provider.analytics['total_revenue'] ?? 0).toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => "${m[1]},")}', Icons.monetization_on_rounded, Colors.greenAccent)),
                    const SizedBox(width: 20),
                    Expanded(child: _buildStatCard('Pending', '\$${(provider.analytics['pending_amount'] ?? 0).toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => "${m[1]},")}', Icons.hourglass_bottom_rounded, Colors.orangeAccent)),
                    const SizedBox(width: 20),
                    Expanded(child: _buildStatCard('Active Invoices', '${provider.analytics['active_invoices'] ?? 0}', Icons.description_rounded, Colors.blueAccent)),
                    const SizedBox(width: 20),
                    Expanded(child: _buildStatCard('Total Leads', '${provider.analytics['total_leads'] ?? 0}', Icons.rocket_launch_rounded, Colors.purpleAccent)),
                ],
              ),
              
              const SizedBox(height: 40),
              const Text('System Performance', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.02),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: BarChart(
                    BarChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      barGroups: [
                        _buildBarGroup(0, (provider.analytics['total_leads'] ?? 0).toDouble(), Colors.purpleAccent),
                        _buildBarGroup(1, (provider.analytics['active_invoices'] ?? 0).toDouble(), Colors.blueAccent),
                        _buildBarGroup(2, (provider.analytics['pending_amount'] ?? 0).toDouble() / 100, Colors.orangeAccent),
                        _buildBarGroup(3, (provider.analytics['total_revenue'] ?? 0).toDouble() / 100, Colors.greenAccent),
                      ],
                    ),
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2D3E),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 20),
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -1)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  BarChartGroupData _buildBarGroup(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 22,
          borderRadius: BorderRadius.circular(6),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 100,
            color: Colors.white.withOpacity(0.05),
          ),
        ),
      ],
    );
  }
}
