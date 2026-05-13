import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/corporate_auth_provider.dart';
import '../models/corporate_data_provider.dart';

class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});

  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<CorporateAuthProvider>(context, listen: false);
      if (auth.token != null) {
        Provider.of<CorporateDataProvider>(context, listen: false)
            .fetchEmployees(auth.token!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final corporateData = Provider.of<CorporateDataProvider>(context);
    final employees = corporateData.employees;

    return Scaffold(
      backgroundColor: AppTheme.bgLow,
      appBar: AppBar(
        title: Text('TEAM MEMBERS', 
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1)),
        centerTitle: true,
      ),
      body: corporateData.isLoading 
          ? const Center(child: CircularProgressIndicator())
          : employees.isEmpty 
              ? _buildEmptyState()
              : _buildEmployeeTable(employees),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.users, size: 64, color: AppTheme.slateGray.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text('No employees found', style: GoogleFonts.outfit(color: AppTheme.primaryBlue, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildEmployeeTable(List<CorporateEmployee> employees) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.glassBorder),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(AppTheme.primaryBlue.withOpacity(0.05)),
            columns: const [
              DataColumn(label: Text('ID')),
              DataColumn(label: Text('NAME')),
              DataColumn(label: Text('EMAIL')),
              DataColumn(label: Text('DEPARTMENT')),
              DataColumn(label: Text('STATUS')),
            ],
            rows: employees.map((emp) => DataRow(
              cells: [
                DataCell(Text(emp.id, style: const TextStyle(fontSize: 12, color: AppTheme.slateGray))),
                DataCell(Text(emp.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text(emp.email)),
                DataCell(Text(emp.department)),
                DataCell(_buildStatusChip(emp.status)),
              ],
            )).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    final isActive = status.toLowerCase() == 'active';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: isActive ? Colors.green : Colors.red,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
