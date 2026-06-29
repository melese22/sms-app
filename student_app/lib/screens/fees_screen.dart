import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/fees_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';

class FeesScreen extends StatefulWidget {
  const FeesScreen({super.key});

  @override
  State<FeesScreen> createState() => _FeesScreenState();
}

class _FeesScreenState extends State<FeesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FeesProvider>().loadFees();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fees'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<FeesProvider>(
        builder: (_, provider, __) {
          if (provider.isLoading && provider.data == null) {
            return const LoadingWidget();
          }
          if (provider.error != null && provider.data == null) {
            return AppErrorWidget(message: provider.error!, onRetry: () => provider.loadFees());
          }

          final data = provider.data!;
          return RefreshIndicator(
            onRefresh: () => provider.loadFees(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  elevation: 2,
                  color: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Text('Total Balance', style: TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 8),
                        Text(formatCurrency(data.totalBalance),
                            style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Invoices', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (data.invoices.isEmpty)
                  const Card(child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No invoices found', textAlign: TextAlign.center),
                  ))
                else
                  ...data.invoices.map((inv) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text('${inv.academicYear} - Term ${inv.term}',
                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: _statusBgColor(inv.status),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(capitalize(inv.status),
                                        style: TextStyle(fontSize: 12, color: _statusColor(inv.status))),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _detailRow('Amount', formatCurrency(num.parse(inv.amount))),
                                  const SizedBox(width: 24),
                                  _detailRow('Paid', formatCurrency(num.parse(inv.totalPaid))),
                                  const SizedBox(width: 24),
                                  _detailRow('Balance', formatCurrency(num.parse(inv.balance))),
                                ],
                              ),
                              if (inv.dueDate != null) ...[
                                const SizedBox(height: 4),
                                Text('Due: ${formatDate(inv.dueDate!)}',
                                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                              ],
                              if (inv.lineItems.isNotEmpty) ...[
                                const Divider(),
                                ...inv.lineItems.map((item) => Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 2),
                                      child: Row(
                                        children: [
                                          Text(item.name, style: const TextStyle(fontSize: 13)),
                                          const Spacer(),
                                          Text(formatCurrency(item.amount), style: const TextStyle(fontSize: 13)),
                                        ],
                                      ),
                                    )),
                              ],
                            ],
                          ),
                        ),
                      )),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      ],
    );
  }

  Color _statusColor(String status) {
    return switch (status) {
      'paid' => AppColors.success,
      'partial' => AppColors.warning,
      'pending' || 'unpaid' => AppColors.error,
      _ => AppColors.textSecondary,
    };
  }

  Color _statusBgColor(String status) {
    return _statusColor(status).withValues(alpha: 0.1);
  }
}
