class Loan {
  double amount;
  double interest;
  double totalPayable;
  String status; // Pending, Active, Paid
  String dueDate;

  DateTime createdAt;
  DateTime? paidAt;
  String userEmail;

  Loan({
    required this.amount,
    required this.interest,
    required this.totalPayable,
    required this.status,
    required this.dueDate,
    required this.createdAt,
    this.paidAt,
    required this.userEmail,
  });
}
