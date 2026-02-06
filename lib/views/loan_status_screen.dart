import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/loan_model.dart';

class LoanStatusScreen extends StatelessWidget {
  final Loan loan;

  const LoanStatusScreen({Key? key, required this.loan}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(loan.status);
    final isOverdue = _isOverdue(loan.dueDate);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Loan Status'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0F2027),
              Color(0xFF172A34),
              Color(0xFF203A43),
              Color(0xFF2C5364),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),

                // 1. Big Amount Card
                _buildAmountCard(context, loan),

                const SizedBox(height: 20),

                // 2. Status Card
                _buildStatusCard(loan, statusColor),

                const SizedBox(height: 20),

                // 3. Details Section
                _buildDetailsSection(loan, statusColor, isOverdue, context),

                const SizedBox(height: 24),

                // 4. Notification (if applicable)
                if (['pending', 'approved'].contains(loan.status.toLowerCase()))
                  _buildNotificationCard(loan),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountCard(BuildContext context, Loan loan) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withOpacity(0.07),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 16,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
        child: Column(
          children: [
            Text(
              'Loan Amount',
              style: TextStyle(
                fontSize: 15,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '৳${loan.amount.toInt()}',
                style: const TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.05,
                  letterSpacing: -1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(Loan loan, Color statusColor) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.07),
        border: Border.all(color: statusColor.withOpacity(0.25)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Current Status',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                _buildStatusChip(loan.status, statusColor),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  _getStatusIcon(loan.status),
                  size: 28,
                  color: statusColor,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    _getStatusMessage(loan.status),
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white.withOpacity(0.92),
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.16),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  Widget _buildDetailsSection(
      Loan loan, Color statusColor, bool isOverdue, BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.07),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.receipt_long_rounded, size: 20, color: Colors.white70),
              SizedBox(width: 8),
              Text(
                'Loan Details',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 360;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: isNarrow ? 1 : 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: isNarrow ? 3.1 : 1.85,
                children: [
                  _buildDetailItem(
                    icon: Icons.percent_rounded,
                    label: 'Interest',
                    value: '৳${loan.interest.toInt()}',
                  ),
                  _buildDetailItem(
                    icon: Icons.account_balance_wallet_rounded,
                    label: 'Total Payable',
                    value: '৳${loan.totalPayable.toInt()}',
                    isPrimary: true,
                    context: context,
                  ),
                  _buildDetailItem(
                    icon: Icons.calendar_today_rounded,
                    label: 'Due Date',
                    value: _formatDate(loan.dueDate),
                    color: isOverdue ? Colors.redAccent : null,
                  ),
                  _buildDetailItem(
                    icon: Icons.update_rounded,
                    label: 'Applied On',
                    value: _formatDate(loan.dueDate),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    bool isPrimary = false,
    BuildContext? context,
    Color? color,
  }) {
    final textColor = color ??
        (isPrimary ? Theme.of(context!).colorScheme.primary : Colors.white);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withOpacity(0.04),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Colors.white60),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(Loan loan) {
    final isPending = loan.status.toLowerCase() == 'pending';
    final color = isPending ? Colors.orangeAccent : Colors.greenAccent.shade400;
    final icon = isPending
        ? Icons.hourglass_top_rounded
        : Icons.check_circle_outline_rounded;
    final title = isPending ? 'Under Review' : 'Approved';
    final message = isPending
        ? 'Your application is being processed. We’ll notify you soon (usually within 1–2 business days).'
        : 'Your loan has been approved! Please repay on time to maintain a good record.';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: color.withOpacity(0.12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 26, color: color),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  // Helpers (mostly unchanged, just cleaned up)
  // ──────────────────────────────────────────────

  IconData _getStatusIcon(String status) {
    final s = status.toLowerCase();
    if (s.contains('approv') || s.contains('active'))
      return Icons.check_circle_outline_rounded;
    if (s.contains('pending')) return Icons.hourglass_top_rounded;
    if (s.contains('reject')) return Icons.cancel_outlined;
    if (s.contains('paid') || s.contains('complete'))
      return Icons.verified_rounded;
    if (s.contains('overdue')) return Icons.warning_amber_rounded;
    return Icons.info_outline_rounded;
  }

  String _getStatusMessage(String status) {
    final s = status.toLowerCase();
    if (s.contains('approv') || s.contains('active'))
      return 'Your loan is approved and currently active.';
    if (s.contains('pending'))
      return 'Your application is under review. Expect update within 1–2 business days.';
    if (s.contains('reject'))
      return 'Application not approved. Contact support for details.';
    if (s.contains('paid') || s.contains('complete'))
      return 'Loan fully repaid and completed.';
    if (s.contains('overdue'))
      return 'Loan is overdue. Please repay immediately to avoid penalties.';
    return 'Status information is being processed.';
  }

  String _formatDate(String dateString) {
    return dateString.split(' ').first;
  }

  Color _getStatusColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('approv') || s.contains('active'))
      return const Color(0xFF00E676);
    if (s.contains('pending')) return const Color(0xFFFFC107);
    if (s.contains('reject')) return const Color(0xFFEF5350);
    if (s.contains('paid') || s.contains('complete'))
      return const Color(0xFF42A5F5);
    if (s.contains('overdue')) return const Color(0xFFD32F2F);
    return Colors.grey.shade400;
  }

  bool _isOverdue(String dueDate) {
    try {
      return DateTime.now().isAfter(DateTime.parse(dueDate));
    } catch (_) {
      return false;
    }
  }
}
