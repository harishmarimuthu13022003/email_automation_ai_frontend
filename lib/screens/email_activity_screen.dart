import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import 'package:intl/intl.dart';

class EmailActivityScreen extends StatelessWidget {
  const EmailActivityScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Email Agent Activity", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                Text("Real-time monitoring of AI processing logs.", style: TextStyle(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 30),
            
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                child: Consumer<DataProvider>(
                  builder: (context, provider, child) {
                    final activities = provider.emailLogs;

                    if (activities.isEmpty) {
                      return const Center(child: Text("No processing logs yet.", style: TextStyle(color: Colors.white24)));
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: activities.length,
                      itemBuilder: (context, index) {
                        final log = activities[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "[${log['timestamp'] != null ? log['timestamp'].toString().contains('T') ? log['timestamp'].split('T').last.substring(0, 5) : log['timestamp'].toString().split(' ').last.substring(0, 5) : '--:--'}] ", 
                                style: const TextStyle(color: Colors.greenAccent, fontFamily: 'monospace', fontSize: 12)
                              ),
                              Text(
                                "${(log['action'] ?? 'EVENT').toString().toUpperCase()}: ", 
                                style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontFamily: 'monospace', fontSize: 12)
                              ),
                              Expanded(
                                child: Text(
                                  "${log['details'] ?? 'Processing completed'}",
                                  style: const TextStyle(color: Colors.white70, fontFamily: 'monospace', fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
