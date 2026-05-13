import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/corporate_auth_provider.dart';
import '../models/corporate_data_provider.dart';

class BulkBookingPage extends StatefulWidget {
  const BulkBookingPage({super.key});

  @override
  State<BulkBookingPage> createState() => _BulkBookingPageState();
}

class _BulkBookingPageState extends State<BulkBookingPage> {
  final _emailController = TextEditingController();
  String? _csvUrl;
  bool _isUploading = false;

  void _handleUpload() async {
    // In a real app, we would use file_picker to select a file, 
    // upload it to S3/Firebase Storage, get the URL, then call our API.
    // For this demonstration, we'll simulate getting a URL.
    setState(() => _isUploading = true);
    await Future.delayed(const Duration(seconds: 2));
    _csvUrl = "https://storage.transgloble.com/uploads/bookings_batch_${DateTime.now().millisecondsSinceEpoch}.csv";
    setState(() => _isUploading = false);
    
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('File uploaded to storage. Now submit to process.')));
  }

  void _handleSubmit() async {
    if (_csvUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please upload a CSV file first.')));
      return;
    }
    
    final auth = Provider.of<CorporateAuthProvider>(context, listen: false);
    final corporateData = Provider.of<CorporateDataProvider>(context, listen: false);
    
    final success = await corporateData.bulkUpload(auth.token!, _csvUrl!, _emailController.text);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bulk upload job started successfully.')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bulk upload failed.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final corporateData = Provider.of<CorporateDataProvider>(context);
    final auth = Provider.of<CorporateAuthProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.bgLow,
      appBar: AppBar(
        title: Text('BULK BOOKING', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTemplateSection(corporateData, auth.token ?? ''),
            const SizedBox(height: 32),
            _buildUploadSection(),
            const SizedBox(height: 32),
            _buildNotificationSection(),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: corporateData.isLoading ? null : _handleSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: corporateData.isLoading 
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('SUBMIT BULK ORDER', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplateSection(CorporateDataProvider provider, String token) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppTheme.glassBorder)),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: const Icon(LucideIcons.download, color: Colors.blue)),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('CSV Template', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('Download the required format for bulk uploads', style: TextStyle(color: AppTheme.slateGray, fontSize: 12)),
              ],
            ),
          ),
          TextButton(
            onPressed: () => provider.downloadTemplate(token),
            child: const Text('DOWNLOAD'),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('UPLOAD CSV FILE', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.slateGray, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        InkWell(
          onTap: _isUploading ? null : _handleUpload,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.glassBorder, style: BorderStyle.solid),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isUploading)
                  const CircularProgressIndicator()
                else ...[
                  Icon(LucideIcons.uploadCloud, size: 48, color: _csvUrl != null ? Colors.green : AppTheme.electricBlue),
                  const SizedBox(height: 16),
                  Text(_csvUrl != null ? 'File Ready: bookings.csv' : 'Click to upload CSV', style: TextStyle(fontWeight: FontWeight.bold, color: _csvUrl != null ? Colors.green : AppTheme.primaryBlue)),
                  const SizedBox(height: 8),
                  const Text('Max size: 10MB', style: TextStyle(color: AppTheme.slateGray, fontSize: 11)),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('NOTIFICATION EMAIL', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.slateGray, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        TextField(
          controller: _emailController,
          decoration: InputDecoration(
            hintText: 'Enter email to receive status updates',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            prefixIcon: const Icon(LucideIcons.mail, size: 18),
          ),
        ),
      ],
    );
  }
}
