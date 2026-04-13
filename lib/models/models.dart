class Lead {
  final String id;
  final String subject;
  final String sender;
  final String body;
  final String status;
  final String date;

  Lead({required this.id, required this.subject, required this.sender, required this.body, required this.status, required this.date});

  factory Lead.fromJson(Map<String, dynamic> json) {
    return Lead(
      id: json['_id'] ?? '',
      subject: json['subject'] ?? 'No Subject',
      sender: json['sender'] ?? json['name'] ?? 'Unknown',
      body: json['body'] ?? json['content'] ?? '',
      status: json['status'] ?? 'pending',
      date: json['created_at'] ?? json['date'] ?? '',
    );
  }
}

class Invoice {
  final String id;
  final String clientName;
  final String clientEmail;
  final double amount;
  final String status;
  final String invoiceId;
  final String description;
  final String dueDate;
  final String pdfPath;

  Invoice({
    required this.id, 
    required this.clientName, 
    required this.clientEmail, 
    required this.amount, 
    required this.status, 
    required this.invoiceId,
    required this.description,
    required this.dueDate,
    required this.pdfPath,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    // Robust amount parsing (handles numbers, strings with $, and commas)
    double parsedAmount = 0.0;
    try {
      var rawAmount = json['amount'];
      if (rawAmount is num) {
        parsedAmount = rawAmount.toDouble();
      } else if (rawAmount is String) {
        // Remove currency symbols and commas
        String cleaned = rawAmount.replaceAll(RegExp(r'[^\d.]'), '');
        parsedAmount = double.tryParse(cleaned) ?? 0.0;
      }
    } catch (e) {
      print("ERR parsing amount: $e");
    }

    return Invoice(
      id: json['_id'] ?? '',
      clientName: json['client_name'] ?? 'Unknown Client',
      clientEmail: json['client_email'] ?? '',
      amount: parsedAmount,
      status: json['status'] ?? 'Pending',
      invoiceId: json['invoice_id'] ?? '',
      description: json['description'] ?? '',
      dueDate: json['due_date'] ?? '',
      pdfPath: json['pdf_path'] ?? '',
    );
  }
}
