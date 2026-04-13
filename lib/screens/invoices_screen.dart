import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../models/models.dart';

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({Key? key}) : super(key: key);

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  String _searchQuery = "";
  String _statusFilter = "All Status";

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 700;
        double horizontalPadding = isMobile ? 16.0 : 30.0;

        return Padding(
          padding: EdgeInsets.fromLTRB(horizontalPadding, isMobile ? 10 : 30, horizontalPadding, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Invoices", style: TextStyle(fontSize: isMobile ? 24 : 32, fontWeight: FontWeight.bold)),
                      if (!isMobile) const Text("Manage and track all generated invoices.", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Provider.of<DataProvider>(context, listen: false).refreshData(),
                        icon: const Icon(Icons.refresh, color: Colors.blueAccent),
                        tooltip: "Sync with Backend",
                      ),
                      const SizedBox(width: 5),
                      if (!isMobile)
                        ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.download_rounded),
                          label: const Text("Export"),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.white12, padding: const EdgeInsets.symmetric(horizontal: 16)),
                        ),
                    ],
                  )
                ],
              ),
              const SizedBox(height: 20),

              // FILTERS
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 45,
                      child: TextField(
                        onChanged: (v) => setState(() => _searchQuery = v),
                        decoration: InputDecoration(
                          hintText: "Search...",
                          prefixIcon: const Icon(Icons.search, color: Colors.white24, size: 20),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.05),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  DropdownButton<String>(
                    value: _statusFilter,
                    dropdownColor: const Color(0xFF1B1B29),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    underline: const SizedBox(),
                    items: ["All Status", "Paid", "Pending", "Overdue"].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (v) => setState(() => _statusFilter = v!),
                  )
                ],
              ),
              const SizedBox(height: 20),

              // LIST
              Expanded(
                child: Consumer<DataProvider>(
                  builder: (context, provider, child) {
                    final filtered = provider.invoices.where((inv) {
                      final matchesSearch = inv.clientName.toLowerCase().contains(_searchQuery.toLowerCase().trim()) || 
                                            inv.invoiceId.toLowerCase().contains(_searchQuery.toLowerCase().trim());
                      
                      final matchesStatus = _statusFilter == "All Status" || 
                                            inv.status.toLowerCase() == _statusFilter.toLowerCase();
                      
                      return matchesSearch && matchesStatus;
                    }).toList();

                    if (provider.isLoading) return const Center(child: CircularProgressIndicator());
                    
                    if (filtered.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.cloud_off_rounded, size: 64, color: Colors.white12),
                            const SizedBox(height: 16),
                            Text(provider.invoices.isEmpty ? "No invoices found on server." : "No matching invoices found.", style: const TextStyle(color: Colors.white24)),
                            const SizedBox(height: 20),
                            TextButton.icon(
                              onPressed: () => provider.refreshData(), 
                              icon: const Icon(Icons.sync), 
                              label: const Text("RE-SYNC DATA"),
                              style: TextButton.styleFrom(foregroundColor: Colors.blueAccent),
                            )
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final inv = filtered[index];
                        return _buildInvoiceCard(inv, provider, isMobile);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInvoiceCard(Invoice inv, DataProvider provider, bool isMobile) {
    bool isPaid = inv.status == 'Paid';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 8 : 12),
            decoration: BoxDecoration(color: Theme.of(context).primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.file_present_rounded, color: Theme.of(context).primaryColor, size: isMobile ? 20 : 24),
          ),
          SizedBox(width: isMobile ? 12 : 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(inv.invoiceId, style: TextStyle(fontWeight: FontWeight.bold, fontSize: isMobile ? 14 : 16)),
                Text(inv.clientName, style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          Text("\$${inv.amount.toStringAsFixed(0)}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: isMobile ? 16 : 18)),
          SizedBox(width: isMobile ? 10 : 30),
          if (!isMobile)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isPaid ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isPaid ? Colors.green.withOpacity(0.3) : Colors.orange.withOpacity(0.3)),
              ),
              child: Text(inv.status.toUpperCase(), style: TextStyle(color: isPaid ? Colors.greenAccent : Colors.orangeAccent, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          SizedBox(width: isMobile ? 5 : 20),
          if (!isPaid)
            IconButton(
              onPressed: () => provider.markAsPaid(inv.invoiceId),
              icon: Icon(Icons.check_circle_outline, color: Colors.greenAccent, size: isMobile ? 20 : 24),
              tooltip: "Mark as Paid",
            ),
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.open_in_new, color: Colors.white38, size: isMobile ? 18 : 20),
          )
        ],
      ),
    );
  }
}
