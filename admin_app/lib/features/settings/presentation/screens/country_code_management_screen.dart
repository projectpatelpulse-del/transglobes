import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/country_code_provider.dart';
import '../../../../core/theme/app_theme.dart';

class CountryCodeManagementScreen extends ConsumerStatefulWidget {
  const CountryCodeManagementScreen({super.key});

  @override
  ConsumerState<CountryCodeManagementScreen> createState() => _CountryCodeManagementScreenState();
}

class _CountryCodeManagementScreenState extends ConsumerState<CountryCodeManagementScreen> {
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  String _selectedStatus = 'Publish';

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _addCode() {
    if (_codeController.text.isNotEmpty && _nameController.text.isNotEmpty) {
      ref.read(countryCodeProvider.notifier).addCountryCode(
        _codeController.text,
        _nameController.text,
        _selectedStatus,
      );
      _codeController.clear();
      _nameController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Country Code Added Successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;
    return Scaffold(
      backgroundColor: const Color(0xFF101622),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isMobile) ...[
                      _buildFormSection(),
                      const SizedBox(height: 24),
                      _buildTableSection(),
                    ] else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 1, child: _buildFormSection()),
                          const SizedBox(width: 24),
                          Expanded(flex: 2, child: _buildTableSection()),
                        ],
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

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric( vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF2D364A), width: 1)),
      ),
      child: Row(
        children: [
          if (MediaQuery.of(context).size.width < 900)
            IconButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu, color: Colors.white, size: 24),
            ),
          const SizedBox(width: 8),
          const Text(
            'Country Code Management',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2D364A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Enter Code',
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: Colors.white70)),
          const SizedBox(height: 8),
          _buildTextField(_codeController, 'Enter Country Code'),
          const SizedBox(height: 16),
          const Text('Enter Country Name',
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: Colors.white70)),
          const SizedBox(height: 8),
          _buildTextField(_nameController, 'Enter Country Name'),
          const SizedBox(height: 16),
          const Text('Select Status',
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: Colors.white70)),
          const SizedBox(height: 8),
          Theme(
            data: Theme.of(context).copyWith(canvasColor: const Color(0xFF1E293B)),
            child: DropdownButtonFormField<String>(
              value: _selectedStatus,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF101622),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: const Color(0xFF2D364A)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: const Color(0xFF2D364A)),
                ),
              ),
              items: ['Publish', 'Unpublish']
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedStatus = v!),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _addCode,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Add Country Code'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: const Color(0xFF101622),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: const Color(0xFF2D364A)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: const Color(0xFF2D364A)),
        ),
      ),
    );
  }

  Widget _buildTableSection() {
    final countryCodes = ref.watch(countryCodeProvider);
    final isSmall = MediaQuery.of(context).size.width < 600;
    
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2D364A)),
      ),
      child: Column(
        children: [
          // Table
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: isSmall ? 600 : 800),
              child: Table(
                border: TableBorder(
                  horizontalInside: BorderSide(color: Colors.white.withOpacity(0.05)),
                ),
                columnWidths: const {
                  0: FlexColumnWidth(1),
                  1: FlexColumnWidth(3),
                  2: FlexColumnWidth(4),
                  3: FlexColumnWidth(3),
                  4: FlexColumnWidth(2),
                },
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.02)),
                    children: const [
                      Padding(padding: EdgeInsets.all(12), child: Text('Sr No.', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70))),
                      Padding(padding: EdgeInsets.all(12), child: Text('Code', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70))),
                      Padding(padding: EdgeInsets.all(12), child: Text('Name', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70))),
                      Padding(padding: EdgeInsets.all(12), child: Text('Status', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70))),
                      Padding(padding: EdgeInsets.all(12), child: Text('Action', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70))),
                    ],
                  ),
                  ...countryCodes.asMap().entries.map((entry) {
                    final index = entry.key;
                    final code = entry.value;
                    return TableRow(
                      children: [
                        Padding(padding: const EdgeInsets.all(12), child: Text('${index + 1}', style: const TextStyle(color: Colors.white))),
                        Padding(padding: const EdgeInsets.all(12), child: Text(code.code, style: const TextStyle(color: Colors.white))),
                        Padding(padding: const EdgeInsets.all(12), child: Text(code.countryName, style: const TextStyle(color: Colors.white))),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: UnconstrainedBox(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: code.status == 'Publish' ? Colors.green.withOpacity(0.2) : Colors.grey.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: code.status == 'Publish' ? Colors.green : Colors.grey),
                              ),
                              child: Text(
                                code.status,
                                style: TextStyle(color: code.status == 'Publish' ? Colors.green : Colors.grey, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(4),
                                icon: const Icon(Icons.edit, color: Colors.green, size: 18),
                                onPressed: () {},
                              ),
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(4),
                                icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                                onPressed: () {
                                  ref.read(countryCodeProvider.notifier).removeCountryCode(code.id);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


