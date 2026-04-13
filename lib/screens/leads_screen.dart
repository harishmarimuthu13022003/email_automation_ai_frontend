import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../models/models.dart';

class LeadsScreen extends StatefulWidget {
  const LeadsScreen({Key? key}) : super(key: key);

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 700;
        double horizontalPadding = isMobile ? 16.0 : 32.0;

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Padding(
            padding: EdgeInsets.fromLTRB(horizontalPadding, isMobile ? 10 : 32, horizontalPadding, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Leads", style: TextStyle(fontSize: isMobile ? 24 : 32, fontWeight: FontWeight.bold)),
                    if (!isMobile) const Text("Potential clients captured by the AI agent.", style: TextStyle(color: Colors.grey)),
                  ],
                ),
                SizedBox(height: isMobile ? 15 : 30),

                // SEARCH
                SizedBox(
                  height: 45,
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: "Search leads...",
                      prefixIcon: const Icon(Icons.search, color: Colors.white24, size: 20),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // LIST
                Expanded(
                  child: Consumer<DataProvider>(
                    builder: (context, provider, child) {
                      final filtered = provider.leads.where((l) {
                        return l.sender.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                               l.subject.toLowerCase().contains(_searchQuery.toLowerCase());
                      }).toList();

                      if (provider.isLoading) return const Center(child: CircularProgressIndicator());
                      
                      if (filtered.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.person_off_rounded, size: 48, color: Colors.white12),
                              const SizedBox(height: 10),
                              Text("No leads found.", style: TextStyle(color: Colors.white.withOpacity(0.2))),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final lead = filtered[index];
                          return _buildLeadCard(lead, isMobile);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLeadCard(Lead lead, bool isMobile) {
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
            decoration: BoxDecoration(color: Colors.purpleAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.person_search_rounded, color: Colors.purpleAccent, size: isMobile ? 20 : 24),
          ),
          SizedBox(width: isMobile ? 12 : 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lead.sender, style: TextStyle(fontWeight: FontWeight.bold, fontSize: isMobile ? 14 : 16)),
                Text(lead.subject, style: const TextStyle(color: Colors.grey, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _showLeadDetails(lead),
            icon: Icon(Icons.visibility_outlined, color: Colors.white60, size: isMobile ? 20 : 24),
          ),
        ],
      ),
    );
  }

  void _showLeadDetails(Lead lead) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1B1B29),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(lead.sender, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("MESSAGE BODY:", style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(lead.body, style: const TextStyle(color: Colors.white70)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CLOSE", style: TextStyle(color: Colors.grey)))
        ],
      ),
    );
  }
}
