import 'package:flutter/material.dart';

import '../data/visit_record.dart';
import '../theme/app_colors.dart';

class FacilitiesPage extends StatelessWidget {
  const FacilitiesPage({
    super.key,
    required this.tr,
    required this.facilities,
    required this.onAddFacility,
    required this.onDeleteFacility,
  });

  final String Function(String, String, String) tr;
  final List<LocalFacility> facilities;
  final Future<void> Function(LocalFacility facility) onAddFacility;
  final Future<void> Function(String id) onDeleteFacility;

  void _showAddDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr(
          'Add Verified Local Facility',
          'स्थानीय स्वास्थ्य केंद्र जोड़ें',
          'स्थानिक आरोग्य केंद्र जोडा',
        )),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: tr('Facility name (PHC/CHC)', 'केंद्र का नाम', 'केंद्राचे नाव'),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: addressCtrl,
                decoration: InputDecoration(
                  labelText: tr('Address / village', 'पता / गाँव', 'पत्ता / गाव'),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: tr('Verified phone number', 'फ़ोन नंबर', 'फोन नंबर'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(tr('Cancel', 'रद्द करें', 'रद्द करा')),
          ),
          FilledButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              await onAddFacility(
                LocalFacility(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: name,
                  address: addressCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                ),
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: Text(tr('Save offline', 'ऑफ़लाइन सहेजें', 'ऑफलाइन जतन करा')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(
                        'Local Healthcare Facilities',
                        'स्थानीय स्वास्थ्य केंद्र',
                        'स्थानिक आरोग्य केंद्रे',
                      ),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tr(
                        'Intentionally empty by default (no fabricated hospitals). Add verified local PHC/CHC details for offline referral slips.',
                        'जानबूझकर खाली रखा गया है (कोई काल्पनिक अस्पताल नहीं)। ऑफ़लाइन रेफरल के लिए सत्यापित PHC/CHC जोड़ें।',
                        'जाणीवपूर्वक रिकामे ठेवले आहे (बनावट रुग्णालये नाहीत). ऑफलाइन रेफरलसाठी सत्यापित PHC/CHC जोडा.',
                      ),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: () => _showAddDialog(context),
                icon: const Icon(Icons.add_location_alt_outlined),
                label: Text(tr('Add facility', 'केंद्र जोड़ें', 'केंद्र जोडा')),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.redBg,
                child: Icon(Icons.call_outlined, color: AppColors.red),
              ),
              title: const Text(
                '108 — National Emergency Ambulance',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                tr(
                  'Always available reference number across India (dial directly from phone app).',
                  'भारत भर में आपातकालीन एम्बुलेंस नंबर।',
                  'भारतभरातील आपत्कालीन रुग्णवाहिका क्रमांक.',
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (facilities.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    const Icon(Icons.local_hospital_outlined,
                        size: 40, color: AppColors.secondaryLavender),
                    const SizedBox(height: 10),
                    Text(
                      tr(
                        'No local facilities saved yet',
                        'अभी कोई स्थानीय केंद्र सहेजा नहीं गया',
                        'अद्याप कोणतेही स्थानिक केंद्र जतन केलेले नाही',
                      ),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tr(
                        'Tap "Add facility" to save your block PHC, CHC, or district hospital offline.',
                        'अपना नजदीकी PHC, CHC या जिला अस्पताल जोड़ने के लिए "केंद्र जोड़ें" दबाएँ।',
                        'तुमचे जवळचे PHC, CHC किंवा जिल्हा रुग्णालय जोडण्यासाठी "केंद्र जोडा" दाबा.',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...facilities.map(
              (facility) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.lavender,
                      child: Icon(Icons.local_hospital_outlined,
                          color: AppColors.primary),
                    ),
                    title: Text(
                      facility.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      [
                        if (facility.address.isNotEmpty) facility.address,
                        if (facility.phone.isNotEmpty) 'Tel: ${facility.phone}',
                      ].join(' • '),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: AppColors.secondaryText),
                      onPressed: () => onDeleteFacility(facility.id),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
}
