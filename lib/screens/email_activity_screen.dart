import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';

class EmailActivityScreen extends StatelessWidget {
  const EmailActivityScreen({Key? key}) : super(key: key);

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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Email Agent Activity", style: TextStyle(fontSize: isMobile ? 24 : 32, fontWeight: FontWeight.bold)),
                    if (!isMobile) const Text("Real-time monitoring of AI processing logs.", style: TextStyle(color: Colors.grey)),
                  ],
                ),
                SizedBox(height: isMobile ? 15 : 30),
                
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
                          padding: EdgeInsets.all(isMobile ? 12 : 20),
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
                                    style: TextStyle(color: Colors.greenAccent, fontFamily: 'monospace', fontSize: isMobile ? 10 : 12)
                                  ),
                                  Text(
                                    "${(log['action'] ?? 'EVENT').toString().toUpperCase()}: ", 
                                    style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontFamily: 'monospace', fontSize: isMobile ? 10 : 12)
                                  ),
                                  Expanded(
                                    child: Text(
                                      "${log['details'] ?? 'Processing completed'}",
                                      style: TextStyle(color: Colors.white70, fontFamily: 'monospace', fontSize: isMobile ? 10 : 12),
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
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}
