import 'package:flutter/material.dart';
import '../providers/provider_dashboard_screen.dart';

class CareersAndPartnersHub extends StatefulWidget {
  const CareersAndPartnersHub({super.key});

  @override
  State<CareersAndPartnersHub> createState() => _CareersAndPartnersHubState();
}

class _CareersAndPartnersHubState extends State<CareersAndPartnersHub> {
  bool _licenseUploaded = false;
  bool _providerPaid = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 950),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Medical Personnel Credential & Recruitment Hub',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Upload Practicing License & Academic Credentials',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Nurses, Doctors, Pharmacists & Lab Technicians: Upload your verified credentials so partner hospitals and clinics can recruit you.',
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF00796B),
                      ),
                      onPressed: () => setState(() => _licenseUploaded = true),
                      icon: const Icon(Icons.upload_file_rounded),
                      label: Text(
                        _licenseUploaded
                            ? 'Credentials Uploaded (Verified)'
                            : 'Upload License Document',
                      ),
                    ),
                    const Divider(height: 28),
                    const SizedBox(
                      height: 420,
                      child: ProviderDashboardScreen(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Service Provider Platform Subscription',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'List Your Clinic, Pharmacy, Lab, or Ambulance Fleet',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Partner Subscription: UGX 150,000 / Quarter — Receive patient bookings, SafeBoda medicine orders, and emergency dispatch alerts.',
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF0288D1),
                      ),
                      onPressed: () => setState(() => _providerPaid = true),
                      icon: const Icon(Icons.payments_rounded),
                      label: Text(
                        _providerPaid
                            ? 'Subscription Active • Listed on AfyaLink'
                            : 'Pay Listing Subscription',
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
}
