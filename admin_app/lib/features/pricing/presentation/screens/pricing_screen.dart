import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/response/pricing_rule_list_response.dart';
import '../controllers/pricing_rule_list_controller.dart';
import '../../../../core/network/dio_provider.dart';

// ─── Pricing Management Screen ───────────────────────────────────────────────
class PricingScreen extends ConsumerWidget {
  const PricingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rulesAsync = ref.watch(pricingRuleListControllerProvider);

    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.topBarBackground,
        elevation: 0,
        title: const Text(
          'Pricing Management',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 34,
            color: AppTheme.textPrimaryDark,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => ref.read(pricingRuleListControllerProvider.notifier).getRules(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: () => _showCreateDialog(context, ref),
            icon: const Icon(Icons.add, color: AppTheme.primaryColor),
          ),
        ],
      ),
      body: rulesAsync.when(
        data: (response) => response.rules.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.price_change_outlined,
                        color: AppTheme.textMutedLight, size: 64),
                    const SizedBox(height: 16),
                    const Text('No pricing rules yet',
                        style: TextStyle(color: AppTheme.textSecondaryDark)),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => _showCreateDialog(context, ref),
                      icon: const Icon(Icons.add),
                      label: const Text('Create New Rule'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: response.rules.length,
                itemBuilder: (context, i) =>
                    _PricingConfigCard(rule: response.rules[i]),
              ),
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor)),
        error: (e, _) => Center(
          child: Text('Error: $e',
              style: const TextStyle(color: AppTheme.textSecondaryDark)),
        ),
      ),
    );
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => _CreatePricingDialog(onSaved: () {
        ref.read(pricingRuleListControllerProvider.notifier).getRules();
      }),
    );
  }
}

// ─── Pricing Config Card ──────────────────────────────────────────────────────
class _PricingConfigCard extends ConsumerWidget {
  final PricingRuleData rule;
  const _PricingConfigCard({required this.rule});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isActive = rule.status == 'active';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive
              ? AppTheme.primaryColor.withOpacity(0.5)
              : AppTheme.lineSoft,
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: ExpansionTile(
        tilePadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: isActive
              ? AppTheme.primaryColor.withOpacity(0.16)
              : const Color(0xFFEFF2F7),
          child: Icon(Icons.price_change_outlined,
              color: isActive ? AppTheme.primaryColor : AppTheme.textSecondaryDark,
              size: 20),
        ),
        title: Row(
          children: [
            Text(rule.name,
                style: const TextStyle(
                    color: AppTheme.textPrimaryDark, fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            if (isActive)
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('ACTIVE',
                    style: TextStyle(
                        color: Colors.green,
                        fontSize: 9,
                        fontWeight: FontWeight.bold)),
              ),
          ],
        ),
        subtitle: Text(
          '${rule.serviceType} • ${rule.city}',
          style: const TextStyle(color: AppTheme.textSecondaryDark, fontSize: 12),
        ),
        iconColor: AppTheme.textSecondaryDark,
        collapsedIconColor: AppTheme.textSecondaryDark,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(color: AppTheme.lineSoft),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _chip('Multiplier',
                        '${rule.multiplier}x'),
                    _chip('Active Hours',
                        rule.activeHours),
                    if (rule.activeDays != null)
                      _chip('Active Days',
                          rule.activeDays!.join(', ')),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showEditDialog(context, ref),
                        icon: const Icon(Icons.edit_outlined,
                            size: 14),
                        label: const Text('Edit'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.textPrimaryDark,
                          side: const BorderSide(
                              color: AppTheme.lineSoft),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!isActive)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              _activate(context, ref),
                          icon: const Icon(Icons.check_circle,
                              size: 14),
                          label: const Text('Set Active'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    if (isActive) const Spacer(),
                    IconButton(
                      onPressed: () => _delete(context, ref),
                      icon: const Icon(Icons.delete_outline, color: AppTheme.danger),
                      tooltip: 'Delete Rule',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.lineSoft),
      ),
      child: Column(
        children: [
          Text(label,
              style:
                  const TextStyle(color: AppTheme.textSecondaryDark, fontSize: 9)),
          Text(value,
              style: const TextStyle(
                  color: AppTheme.textPrimaryDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => _CreatePricingDialog(
        existing: rule.toJson(),
        onSaved: () => ref.read(pricingRuleListControllerProvider.notifier).getRules(),
      ),
    );
  }

  Future<void> _activate(BuildContext context, WidgetRef ref) async {
    try {
      final dio = ref.read(dioProvider);
      final ruleId = rule.ruleId.isNotEmpty ? rule.ruleId : (rule.toJson()['_id'] ?? '');
      await dio.put('admin/pricing-rules/$ruleId',
          data: {'isActive': true});
      ref.read(pricingRuleListControllerProvider.notifier).getRules();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.backgroundColorDark,
        title: const Text('Delete Rule', style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to delete this pricing rule?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: AppTheme.danger))),
        ],
      ),
    ) ?? false;

    if (!confirm) return;

    try {
      final dio = ref.read(dioProvider);
      final ruleId = rule.ruleId.isNotEmpty ? rule.ruleId : (rule.toJson()['_id'] ?? '');
      print('>>> Deleting rule with ID: "$ruleId" | Raw JSON: ${rule.toJson()}');
      if (ruleId.isEmpty) {
        throw Exception('Rule ID is empty! Cannot delete.');
      }
      await dio.delete('admin/pricing-rules/$ruleId');
      ref.read(pricingRuleListControllerProvider.notifier).getRules();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pricing rule deleted'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}

// ─── Create/Edit Pricing Dialog ───────────────────────────────────────────────
class _CreatePricingDialog extends ConsumerStatefulWidget {
  final Map<String, dynamic>? existing;
  final VoidCallback onSaved;
  const _CreatePricingDialog({this.existing, required this.onSaved});

  @override
  ConsumerState<_CreatePricingDialog> createState() =>
      _CreatePricingDialogState();
}

class _CreatePricingDialogState extends ConsumerState<_CreatePricingDialog> {
  final _nameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _serviceTypeCtrl = TextEditingController();
  final _multiplierCtrl = TextEditingController(text: '1.0');
  final _hoursCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final e = widget.existing!;
      _nameCtrl.text = e['name'] ?? '';
      _cityCtrl.text = e['city'] ?? '';
      _serviceTypeCtrl.text = e['serviceType'] ?? '';
      _multiplierCtrl.text = (e['multiplier'] ?? 1.0).toString();
      _hoursCtrl.text = e['activeHours'] ?? '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cityCtrl.dispose();
    _serviceTypeCtrl.dispose();
    _multiplierCtrl.dispose();
    _hoursCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      final dio = ref.read(dioProvider);
      final data = {
        'ruleName': _nameCtrl.text.trim(),
        'applicableCities': [_cityCtrl.text.trim()],
        'applicableVehicles': [_serviceTypeCtrl.text.trim()],
        'multiplier': double.tryParse(_multiplierCtrl.text) ?? 1.0,
        // _hoursCtrl could be parsed if we add dayOfWeek/hours support
        'isActive': widget.existing != null ? (widget.existing!['isActive'] ?? true) : true,
      };

      if (widget.existing != null) {
        final ruleId = widget.existing!['_id'] ?? widget.existing!['ruleId'];
        await dio.put('admin/pricing-rules/$ruleId', data: data);
      } else {
        await dio.post('admin/pricing-rules', data: data);
      }

      widget.onSaved();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.backgroundColorDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 16, 0),
              child: Row(
                children: [
                  Text(
                    widget.existing == null
                        ? 'Create Pricing Rule'
                        : 'Edit Pricing Rule',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white54),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _field('Rule Name *', _nameCtrl),
                    _field('City', _cityCtrl),
                    _field('Service Type (ride/logistics)', _serviceTypeCtrl),
                    _field('Multiplier (e.g. 1.5)', _multiplierCtrl, isNum: true),
                    _field('Active Hours (e.g. 22:00-05:00)', _hoursCtrl),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : Text(
                                widget.existing == null ? 'Create' : 'Update',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {bool isNum = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        style: const TextStyle(color: Colors.white),
        keyboardType: isNum ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white54, fontSize: 12),
          filled: true,
          fillColor: Colors.white.withOpacity(0.05),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.white24),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.white24),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: AppTheme.primaryColor),
          ),
        ),
      ),
    );
  }
}
