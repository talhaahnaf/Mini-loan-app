import 'package:basic/controllers/storage_controller.dart';
import 'package:basic/data/current_user.dart';
import 'package:flutter/material.dart';
import '../controllers/loan_controller.dart';
import '../models/loan_model.dart';
import 'loan_status_screen.dart';

class ApplyLoanScreen extends StatefulWidget {
  final Function(Loan) onLoanApplied;

  const ApplyLoanScreen({Key? key, required this.onLoanApplied})
      : super(key: key);

  @override
  State<ApplyLoanScreen> createState() => _ApplyLoanScreenState();
}

class _ApplyLoanScreenState extends State<ApplyLoanScreen> {
  final LoanController loanController = LoanController();
  final StorageController storage = StorageController();

  double loanAmount = 5000;
  double maxSliderValue = 10000;

  double get interest => loanAmount * 0.05;
  double get totalPayable => loanAmount + interest;

  @override
  void initState() {
    super.initState();
    _updateMaxSlider();
  }

  Future<void> _updateMaxSlider() async {
    if (CurrentUser.email == null) return;

    final loans = await storage.getLoans(CurrentUser.email!);
    final remaining = loanController.remainingLimit(loans);

    setState(() {
      maxSliderValue = remaining > 0 ? remaining : 0;
      if (loanAmount > maxSliderValue) loanAmount = maxSliderValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Apply for Loan'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Text(
                'How much do you need?',
                style: theme.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Slide to choose your loan amount',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 40),
              Center(
                child: Column(
                  children: [
                    Text(
                      '৳${loanAmount.toInt()}',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                    Text(
                      'Loan Amount',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Remaining limit: ৳${maxSliderValue.toInt()}',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: Colors.grey[700]),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 8,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 16),
                  overlayShape:
                      const RoundSliderOverlayShape(overlayRadius: 32),
                  activeTrackColor: colorScheme.primary,
                  inactiveTrackColor: colorScheme.primary.withOpacity(0.2),
                  thumbColor: Colors.white,
                  overlayColor: colorScheme.primary.withOpacity(0.2),
                  valueIndicatorColor: colorScheme.primary,
                  valueIndicatorTextStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Slider(
                  min: 1000,
                  max: maxSliderValue < 1000 ? 1000 : maxSliderValue,
                  divisions: ((maxSliderValue - 1000) ~/ 1000).clamp(1, 9),
                  value: loanAmount.clamp(1000, maxSliderValue),
                  label: '৳${loanAmount.toInt()}',
                  onChanged: maxSliderValue <= 0
                      ? null
                      : (value) {
                          setState(() => loanAmount = value);
                        },
                ),
              ),
              const SizedBox(height: 40),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      _buildBreakdownRow(
                          'Loan Amount', '৳${loanAmount.toInt()}',
                          bold: true),
                      const Divider(height: 32),
                      _buildBreakdownRow(
                          'Interest (5%)', '৳${interest.toInt()}'),
                      const Divider(height: 32),
                      _buildBreakdownRow(
                        'Total to Pay',
                        '৳${totalPayable.toInt()}',
                        color: colorScheme.primary,
                        bold: true,
                        large: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 48),
              FilledButton.tonal(
                onPressed: maxSliderValue <= 0
                    ? null
                    : () async {
                        if (CurrentUser.email == null) return;

                        final loans =
                            await storage.getLoans(CurrentUser.email!);

                        // Cooldown check
                        if (!loanController.canReapplyAfterPaid(loans)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'You can apply for a new loan 2 days after last repayment.'),
                            ),
                          );
                          return;
                        }

                        // Max 10k in 60 days check
                        if (!loanController.canTakeLoan(
                          allLoans: loans,
                          newAmount: loanAmount,
                        )) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Loan limit exceeded (10,000 in 2 months)'),
                            ),
                          );
                          return;
                        }

                        // Create loan
                        final loan = loanController.createLoan(loanAmount);
                        loans.add(loan);
                        await loanController.saveLoans(loans);

                        widget.onLoanApplied(loan);

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LoanStatusScreen(loan: loan),
                          ),
                        );
                      },
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Apply Now',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBreakdownRow(
    String label,
    String value, {
    bool bold = false,
    bool large = false,
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: large ? 18 : 16,
            color: Colors.grey[700],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: large ? 22 : 18,
            fontWeight: bold ? FontWeight.bold : FontWeight.w600,
            color: color ?? Colors.black87,
          ),
        ),
      ],
    );
  }
}
