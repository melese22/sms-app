class FeesResponse {
  final List<Invoice> invoices;
  final num totalBalance;

  FeesResponse({required this.invoices, required this.totalBalance});

  factory FeesResponse.fromJson(Map<String, dynamic> json) {
    return FeesResponse(
      invoices: (json['invoices'] as List?)
              ?.map((e) => Invoice.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      totalBalance: (json['total_balance'] as num?) ?? 0,
    );
  }
}

class Invoice {
  final String id;
  final String academicYear;
  final int term;
  final num amount;
  final String status;
  final String? dueDate;
  final num totalPaid;
  final num balance;
  final List<LineItem> lineItems;

  Invoice({
    required this.id,
    required this.academicYear,
    required this.term,
    required this.amount,
    required this.status,
    this.dueDate,
    required this.totalPaid,
    required this.balance,
    required this.lineItems,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'] as String? ?? '',
      academicYear: json['academic_year'] as String? ?? '',
      term: json['term'] as int? ?? 0,
      amount: (json['amount'] as num?) ?? 0,
      status: json['status'] as String? ?? '',
      dueDate: json['due_date'] as String?,
      totalPaid: (json['total_paid'] as num?) ?? 0,
      balance: (json['balance'] as num?) ?? 0,
      lineItems: (json['line_items'] as List?)
              ?.map((e) => LineItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class LineItem {
  final String name;
  final num amount;

  LineItem({required this.name, required this.amount});

  factory LineItem.fromJson(Map<String, dynamic> json) {
    return LineItem(
      name: json['name'] as String? ?? '',
      amount: (json['amount'] as num?) ?? 0,
    );
  }
}
