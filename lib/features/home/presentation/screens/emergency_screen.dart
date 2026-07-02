import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  static const _helplines = [
    _Helpline(
      name: 'Emergency (Rescue 1122)',
      number: '1122',
      icon: Icons.emergency_rounded,
      color: Color(0xFFC62828),
      description: 'Ambulance, fire & rescue — 24/7',
    ),
    _Helpline(
      name: 'Police Emergency',
      number: '15',
      icon: Icons.local_police_rounded,
      color: Color(0xFF1565C0),
      description: 'Police helpline for immediate help',
    ),
    _Helpline(
      name: 'GDA Tourist Helpline',
      number: '+92-992-355-000',
      icon: Icons.support_agent_rounded,
      color: Color(0xFF2E7D32),
      description: 'Galiyat Development Authority assistance',
    ),
    _Helpline(
      name: 'Highway Police',
      number: '130',
      icon: Icons.directions_car_rounded,
      color: Color(0xFFE65100),
      description: 'Murree Expressway & road emergencies',
    ),
    _Helpline(
      name: 'Edhi Ambulance',
      number: '115',
      icon: Icons.medical_services_rounded,
      color: Color(0xFF0D9488),
      description: 'Private ambulance service',
    ),
  ];

  Future<void> _callNumber(BuildContext context, String number) async {
    final uri = Uri.parse('tel:$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Call nahi ho saki: $number'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Emergency Services'),
        backgroundColor: const Color(0xFFC62828),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFC62828), Color(0xFFE53935)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.white, size: 36),
                  SizedBox(height: 12),
                  Text(
                    'Emergency Helplines',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Galiyat mein kisi bhi emergency ke liye neeche diye numbers par call karein.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Quick Dial',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 12),
            ..._helplines.map(
              (h) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _HelplineCard(
                  helpline: h,
                  onCall: () => _callNumber(context, h.number),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: Colors.amber.shade800),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Landslide ya barish ki surat mein Murree Expressway par ahista drive karein.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.amber.shade900,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Helpline {
  final String name;
  final String number;
  final IconData icon;
  final Color color;
  final String description;

  const _Helpline({
    required this.name,
    required this.number,
    required this.icon,
    required this.color,
    required this.description,
  });
}

class _HelplineCard extends StatelessWidget {
  final _Helpline helpline;
  final VoidCallback onCall;

  const _HelplineCard({required this.helpline, required this.onCall});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 0,
      child: InkWell(
        onTap: onCall,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: helpline.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(helpline.icon, color: helpline.color, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      helpline.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      helpline.description,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: helpline.color,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.phone_rounded, color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          helpline.number,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
