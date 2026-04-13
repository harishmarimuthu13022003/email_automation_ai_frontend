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
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Leads", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                Text("Potential clients captured by the AI agent.", style: TextStyle(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 30),

            // SEARCH
            TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: "Search by sender or subject...",
                prefixIcon: const Icon(Icons.search, color: Colors.white24),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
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
                  if (filtered.isEmpty) return const Center(child: Text("No leads found."));

                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final lead = filtered[index];
                      return _buildLeadCard(lead);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeadCard(Lead lead) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.purpleAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.person_search_rounded, color: Colors.purpleAccent),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lead.sender, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(lead.subject, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _showLeadDetails(lead),
            icon: const Icon(Icons.visibility_outlined, color: Colors.white60),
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
