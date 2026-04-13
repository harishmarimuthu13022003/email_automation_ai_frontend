import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class ApiService {
  // RUN LOCALLY: flutter run -d chrome
  static const String baseUrl = 'https://email-automation-ai-backend.onrender.com/api';
  // static const String baseUrl = 'http://localhost:8001/api';

  Future<Map<String, dynamic>> getStats() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/stats'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      print('Error fetching stats: $e');
    }
    return {"total_revenue": 0, "pending_amount": 0, "total_leads": 0, "active_invoices": 0};
  }

  Future<List<Lead>> getLeads() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/leads'));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((i) => Lead.fromJson(i)).toList();
      }
    } catch (e) {
      print('Error fetching leads: $e');
    }
    return [];
  }

  Future<List<Invoice>> getInvoices() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/invoices'));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        List<Invoice> invoiceList = [];
        for (var item in data) {
          try {
            invoiceList.add(Invoice.fromJson(item));
          } catch (itemError) {
            print("Error parsing single invoice: $itemError");
          }
        }
        return invoiceList;
      }
    } catch (e) {
      print('Error fetching invoices: $e');
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getEmailLogs() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/email-logs'));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      print('Error fetching logs: $e');
    }
    return [];
  }

  Future<void> markInvoiceAsPaid(String invoiceId) async {
    await http.put(Uri.parse('$baseUrl/invoices/$invoiceId/paid'));
  }

  Future<void> processEmails() async {
    try {
      await http.post(Uri.parse('$baseUrl/process-email'));
    } catch (e) {
      print('Error processing emails: $e');
    }
  }
}
