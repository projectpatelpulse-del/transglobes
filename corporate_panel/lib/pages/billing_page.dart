import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/corporate_auth_provider.dart';
import '../models/corporate_data_provider.dart';

class BillingPage extends StatefulWidget {
  const BillingPage({super.key});

  @override
  State<BillingPage> createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<CorporateAuthProvider>(context, listen: false);
      if (auth.token != null) {
        Provider.of<CorporateDataProvider>(context, listen: false)
            .fetchCreditStatus(auth.token!);
      }
    });
  }

  void _showLimitIncreaseModal() {
    final auth = Provider.of<CorporateAuthProvider>(context, listen: false);
    final corporateData = Provider.of<CorporateDataProvider>(context, listen: false);
    final limitController = TextEditingController();
    final reasonController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Request Limit Increase', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            TextField(
              controller: limitController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Requested Limit', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Reason', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                final success = await corporateData.requestCreditLimitIncrease(
                  auth.token!,
                  double.tryParse(limitController.text) ?? 0,
                  reasonController.text,
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(success ? 'Request Submitted' : 'Request Failed')),
                );
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text('SUBMIT REQUEST'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showInvoiceGenModal() {
    final auth = Provider.of<CorporateAuthProvider>(context, listen: false);
    final corporateData = Provider.of<CorporateDataProvider>(context, listen: false);
    String selectedMonth = DateFormat('yyyy-MM').format(DateTime.now());
    String selectedFormat = 'pdf';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generate Invoice'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: selectedFormat,
              items: ['pdf', 'excel'].map((f) => DropdownMenuItem(value: f, child: Text(f.toUpperCase()))).toList(),
              onChanged: (val) => selectedFormat = val!,
              decoration: const InputDecoration(labelText: 'Format'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          ElevatedButton(
            onPressed: () async {
              final url = await corporateData.generateInvoice(auth.token!, selectedMonth, selectedFormat);
              Navigator.pop(context);
              if (url != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Invoice Generated: $url')),
                );
              }
            },
            child: const Text('GENERATE'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final corporateData = Provider.of<CorporateDataProvider>(context);
    final status = corporateData.creditStatus;
    final currencyFormat = NumberFormat.currency(symbol: '₹');

    return Scaffold(
      backgroundColor: AppTheme.bgLow,
      appBar: AppBar(
        title: Text('BILLING & INVOICES', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1)),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(LucideIcons.filePlus), onPressed: _showInvoiceGenModal),
        ],
      ),
      body: corporateData.isLoading && status == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  if (status != null) _buildCreditStatusCard(status, currencyFormat),
                  const SizedBox(height: 32),
                  _buildSectionHeader('RECENT INVOICES'),
                  const SizedBox(height: 16),
                  _buildInvoiceItem('INV-98210', 'Mar 08, 2026', 15200.0, 'Paid', currencyFormat),
                  _buildInvoiceItem('INV-98209', 'Mar 01, 2026', 8400.0, 'Paid', currencyFormat),
                  const SizedBox(height: 32),
                  _buildPaymentMethods(),
                ],
              ),
            ),
    );
  }

  Widget _buildCreditStatusCard(CreditStatus status, NumberFormat format) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: AppTheme.primaryBlue.withOpacity(0.2), blurRadius: 40, offset: const Offset(0, 20))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('CREDIT STATUS', style: GoogleFonts.outfit(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 2)),
              Text('Used: ${status.usagePercentage.toStringAsFixed(1)}%', style: const TextStyle(color: Colors.white70, fontSize: 10)),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: status.usagePercentage / 100,
            backgroundColor: Colors.white10,
            valueColor: AlwaysStoppedAnimation<Color>(status.usagePercentage > 90 ? Colors.red : AppTheme.electricBlue),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStat('LIMIT', format.format(status.creditLimit)),
              _buildStat('USED', format.format(status.creditUsed)),
              _buildStat('REMAINING', format.format(status.creditRemaining)),
            ],
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: _showLimitIncreaseModal,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.electricBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size.fromHeight(50),
            ),
            child: const Text('REQUEST LIMIT INCREASE', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white30, fontSize: 10, fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.slateGray, letterSpacing: 1.5)),
        TextButton(onPressed: () {}, child: const Text('View All', style: TextStyle(fontSize: 12))),
      ],
    );
  }

  Widget _buildInvoiceItem(String id, String date, double amount, String status, NumberFormat format) {
    bool isPending = status == 'Pending';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.glassBorder)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppTheme.bgLow, borderRadius: BorderRadius.circular(10)), child: const Icon(LucideIcons.fileText, color: AppTheme.electricBlue, size: 18)),
              const SizedBox(width: 16),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(id, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                Text(date, style: const TextStyle(fontSize: 11, color: AppTheme.slateGray)),
              ]),
            ],
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(format.format(amount), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
            Text(status, style: TextStyle(color: isPending ? Colors.orange : Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
          ]),
        ],
      ),
    );
  }

  Widget _buildPaymentMethods() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('PAYMENT METHODS', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.slateGray, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.glassBorder)),
          child: Row(
            children: [
              const Icon(LucideIcons.creditCard, color: AppTheme.primaryBlue, size: 24),
              const SizedBox(width: 16),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Corporate Visa **** 9911', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text('Expires 09/27', style: TextStyle(fontSize: 11, color: AppTheme.slateGray)),
              ])),
              const Icon(LucideIcons.chevronRight, size: 16, color: AppTheme.slateGray),
            ],
          ),
        ),
      ],
    );
  }
}
