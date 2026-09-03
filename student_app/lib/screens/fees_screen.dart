import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/fees_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/loading_widget.dart';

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
      backgroundColor: AppColors.background,
      body: Consumer<FeesProvider>(
        builder: (_, provider, _) {
          if (provider.isLoading && provider.data == null) {
            return const Center(child: LoadingWidget(message: 'Loading fees...'));
          }
          if (provider.error != null && provider.data == null) {
            return Center(
              child: AppErrorWidget(
                message: provider.error!,
                onRetry: () => provider.loadFees(),
              ),
            );
          }
          if (provider.data == null) {
            return const Center(child: LoadingWidget(message: 'Loading fees...'));
          }

          final data = provider.data!;
          final totalBalance = data.totalBalance;
          final totalAmount = data.invoices.fold<num>(0, (sum, inv) => sum + inv.amount);
          final totalPaid = data.invoices.fold<num>(0, (sum, inv) => sum + inv.totalPaid);

          return RefreshIndicator(
            onRefresh: () => provider.loadFees(),
            color: AppColors.primary,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  pinned: true,
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  title: Text(
                    'Fees & Payments',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildBalanceCard(totalBalance, totalAmount, totalPaid),
                        const SizedBox(height: 16),
                        _buildBreakdownBar(totalAmount, totalPaid),
                        const SizedBox(height: 20),
                        Text(
                          'Invoices',
                          style: GoogleFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (data.invoices.isEmpty)
                          _buildEmptyState()
                        else
                          ...data.invoices.map((inv) => _buildInvoiceTile(inv)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBalanceCard(num balance, num totalAmount, num totalPaid) {
    final hasBalance = balance > 0;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: hasBalance ? AppGradients.gold : AppGradients.success,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (hasBalance ? AppColors.gold : AppColors.success).withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              'Outstanding Balance',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.white.withValues(alpha: 0.8)),
            ),
            const SizedBox(height: 8),
            Text(
              formatCurrency(balance),
              style: GoogleFonts.poppins(fontSize: 40, fontWeight: FontWeight.w700, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildMiniStat('Total', formatCurrency(totalAmount), Icons.receipt_rounded)),
                const SizedBox(width: 12),
                Expanded(child: _buildMiniStat('Paid', formatCurrency(totalPaid), Icons.check_circle_rounded)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white.withValues(alpha: 0.8), size: 16),
          const SizedBox(height: 6),
          Text(label, style: GoogleFonts.inter(color: Colors.white.withValues(alpha: 0.7), fontSize: 11)),
          const SizedBox(height: 2),
          Text(value, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildBreakdownBar(num total, num paid) {
    final paidRatio = total > 0 ? (paid / total) : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppShadows.small,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Payment Progress', style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary)),
              Text('${(paidRatio * 100).toStringAsFixed(0)}%', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: paidRatio.toDouble(),
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(paidRatio > 0.7 ? AppColors.success : AppColors.warning),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildLegendDot(AppColors.success, 'Paid'),
              const SizedBox(width: 16),
              _buildLegendDot(AppColors.divider, 'Remaining'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(label, style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }

  Widget _buildInvoiceTile(dynamic invoice) {
    final isPaid = invoice.status.toLowerCase() == 'paid';
    final color = isPaid ? AppColors.success : AppColors.warning;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppShadows.small,
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isPaid ? Icons.check_circle_rounded : Icons.receipt_long_rounded,
              color: color,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Term ${invoice.term} - ${invoice.academicYear}',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'Due: ${invoice.dueDate ?? 'N/A'}',
                      style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 12),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        invoice.status.toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatCurrency(invoice.balance),
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16, color: color),
              ),
              Text(
                'of ${formatCurrency(invoice.amount)}',
                style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.receipt_long_rounded, size: 56, color: AppColors.textSecondary.withValues(alpha: 0.3)),
            const SizedBox(height: 12),
            Text('No invoices yet', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
