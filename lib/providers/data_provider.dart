import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class DataProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  Map<String, dynamic> analytics = {};
  List<Lead> leads = [];
  List<Invoice> invoices = [];
  List<Map<String, dynamic>> emailLogs = [];
  bool isLoading = false;

  DataProvider() {
    refreshData();
  }

  Future<void> refreshData() async {
    // Only show full loader if data is completely empty (initial load)
    if (analytics.isEmpty && leads.isEmpty && invoices.isEmpty) {
      isLoading = true;
      notifyListeners();
    }

    try {
      final results = await Future.wait([
        _apiService.getStats(),
        _apiService.getLeads(),
        _apiService.getInvoices(),
        _apiService.getEmailLogs(),
      ]);
      
      analytics = results[0] as Map<String, dynamic>;
      leads = results[1] as List<Lead>;
      invoices = results[2] as List<Invoice>;
      emailLogs = results[3] as List<Map<String, dynamic>>;
    } catch (e) {
      print("Error loading data: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> markAsPaid(String invoiceId) async {
    await _apiService.markInvoiceAsPaid(invoiceId);
    await refreshData();
  }

  Future<void> triggerAgent() async {
    isLoading = true;
    notifyListeners();
    await _apiService.processEmails();
    await refreshData();
  }
}
